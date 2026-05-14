package com.example.digits_rp


import io.flutter.embedding.android.FlutterActivity

import com.digits.reporting.drp.DrpRenderer
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    private val channelName = "digits_drp_renderer"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                val drpJson = call.argument<String>("drpJson") ?: ""
                val parametersJson = call.argument<String>("parametersJson") ?: "{}"
                val datasetsJson = call.argument<String>("datasetsJson") ?: "{}"

                val outputFile = File(
                    cacheDir,
                    "digits_report_${System.currentTimeMillis()}.pdf"
                )

                when (call.method) {
                    "renderPdfBytes" -> renderPdf(
                        drpJson,
                        parametersJson,
                        datasetsJson,
                        outputFile,
                        returnBytes = true,
                        result = result
                    )

                    "renderPdfFilePath" -> renderPdf(
                        drpJson,
                        parametersJson,
                        datasetsJson,
                        outputFile,
                        returnBytes = false,
                        result = result
                    )

                    else -> result.notImplemented()
                }
            }
    }

    private fun renderPdf(
    drpJson: String,
    parametersJson: String,
    datasetsJson: String,
    outputFile: File,
    returnBytes: Boolean,
    result: MethodChannel.Result
) {
    val options = DrpRenderer.Options(900L, 20000L, 794, 1123)
    val renderer = DrpRenderer(this, options)

    renderer.renderToFile(
        drpJson,
        parametersJson,
        datasetsJson,
        outputFile,
        object : DrpRenderer.Callback {
            override fun onSuccess(pdfFile: File) {
                try {
                    if (returnBytes) {
                        result.success(pdfFile.readBytes())
                    } else {
                        result.success(pdfFile.absolutePath)
                    }
                } catch (error: Throwable) {
                    result.error("DRP_READ_ERROR", error.message, null)
                }
            }

            override fun onError(error: Throwable) {
                result.error("DRP_RENDER_ERROR", error.message, null)
            }
        }
    )
}
}
