package com.electricitybillpakistan

import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.net.Uri
import android.print.PrintAttributes
import android.print.PrintManager
import android.view.View
import android.view.ViewGroup
import android.webkit.WebView
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream

/**
 * Hosts the `electricity_bill/webview` channel used by `BillWebViewScreen`
 * for the actions the original native app performed on its WebView:
 * printing the bill page, capturing it as a PNG (for the share button),
 * and sending a cropped bill image to the sister QR-scanner app.
 */
class MainActivity : FlutterActivity() {
    private companion object {
        const val CHANNEL = "electricity_bill/webview"
        const val QR_SCANNER_PACKAGE = "com.nextep.qrscanner"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "printCurrentPage" -> result.success(printCurrentPage())
                    "captureWebViewPng" -> result.success(captureWebViewPng())
                    "sendImageToQrScanner" -> {
                        val png = call.argument<ByteArray>("png")
                        result.success(png != null && sendImageToQrScanner(png))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Finds the visible WebView created by webview_flutter in the view tree. */
    private fun findWebView(): WebView? {
        var best: WebView? = null
        var bestArea = 0L
        fun visit(view: View) {
            if (view is WebView && view.visibility == View.VISIBLE) {
                val area = view.width.toLong() * view.height.toLong()
                if (area > bestArea) {
                    bestArea = area
                    best = view
                }
            }
            if (view is ViewGroup) {
                for (i in 0 until view.childCount) {
                    visit(view.getChildAt(i))
                }
            }
        }
        window?.decorView?.let { visit(it) }
        return best
    }

    private fun printCurrentPage(): Boolean {
        val webView = findWebView() ?: return false
        val printManager = getSystemService(PRINT_SERVICE) as? PrintManager
            ?: return false
        printManager.print(
            " Printbill Job",
            webView.createPrintDocumentAdapter("Printbill"),
            PrintAttributes.Builder().build(),
        )
        return true
    }

    private fun captureWebViewPng(): ByteArray? {
        val webView = findWebView() ?: return null
        if (webView.width <= 0 || webView.height <= 0) {
            return null
        }
        val bitmap = Bitmap.createBitmap(
            webView.width,
            webView.height,
            Bitmap.Config.ARGB_8888,
        )
        val canvas = Canvas(bitmap)
        canvas.drawColor(Color.WHITE)
        canvas.translate(-webView.scrollX.toFloat(), -webView.scrollY.toFloat())
        webView.draw(canvas)
        val stream = ByteArrayOutputStream()
        val ok = bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
        bitmap.recycle()
        return if (ok) stream.toByteArray() else null
    }

    private fun isQrScannerInstalled(): Boolean {
        return try {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(QR_SCANNER_PACKAGE, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun openQrScannerPlayStore(): Boolean {
        try {
            startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$QR_SCANNER_PACKAGE")),
            )
            return true
        } catch (e: ActivityNotFoundException) {
            return try {
                startActivity(
                    Intent(
                        Intent.ACTION_VIEW,
                        Uri.parse("https://play.google.com/store/apps/details?id=$QR_SCANNER_PACKAGE"),
                    ),
                )
                true
            } catch (e2: ActivityNotFoundException) {
                false
            }
        }
    }

    private fun sendImageToQrScanner(png: ByteArray): Boolean {
        return try {
            val dir = File(cacheDir, "qrscanner_shared")
            if (!dir.exists()) {
                dir.mkdirs()
            }
            val file = File(dir, "bill_webview_${System.currentTimeMillis()}.png")
            FileOutputStream(file).use { it.write(png) }
            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.qrscanner.fileprovider",
                file,
            )
            if (!isQrScannerInstalled()) {
                openQrScannerPlayStore()
                return true
            }
            val intent = Intent(Intent.ACTION_SEND).apply {
                setPackage(QR_SCANNER_PACKAGE)
                type = "image/png"
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            grantUriPermission(QR_SCANNER_PACKAGE, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            openQrScannerPlayStore()
        } catch (e: Exception) {
            false
        }
    }
}
