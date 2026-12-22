package com.qingcheng.native_bridge

import android.content.Context
import android.os.StatFs
import android.os.Environment
import io.flutter.plugin.common.MethodChannel.Result
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest

class StorageCleaner(private val context: Context) {

    fun cleanCache(result: Result) {
        try {
            var freed = 0L
            // Clean app cache directories
            val cacheDir = context.cacheDir
            if (cacheDir.exists()) {
                freed += deleteDirContents(cacheDir)
            }
            val externalCacheDir = context.externalCacheDir
            if (externalCacheDir != null && externalCacheDir.exists()) {
                freed += deleteDirContents(externalCacheDir)
            }
            result.success(mapOf(
                "freedBytes" to freed,
                "success" to true,
                "message" to "清理完成，释放 ${formatSize(freed)}",
            ))
        } catch (e: Exception) {
            result.error("CLEAN_CACHE_ERROR", e.message, null)
        }
    }

    fun scanLargeFiles(result: Result) {
        try {
            val files = mutableListOf<Map<String, Any>>()
            val roots = listOf(
                File(Environment.getExternalStorageDirectory()?.absolutePath ?: "/sdcard"),
                File(Environment.getDataDirectory(), "media"),
            )
            for (root in roots) {
                if (root.exists()) {
                    scanDir(root, files, maxDepth = 3)
                }
            }
            result.success(files)
        } catch (e: Exception) {
            result.error("SCAN_LARGE_FILES_ERROR", e.message, null)
        }
    }

    fun cleanTempFiles(result: Result) {
        try {
            var freed = 0L
            val tempDirs = listOf(
                File(context.cacheDir, "temp"),
                File(Environment.getExternalStorageDirectory(), "temp"),
                File(Environment.getExternalStorageDirectory(), "Download/temp"),
            )
            for (dir in tempDirs) {
                if (dir.exists()) {
                    freed += deleteDirContents(dir)
                }
            }
            result.success(mapOf(
                "freedBytes" to freed,
                "success" to true,
                "message" to "清理临时文件完成，释放 ${formatSize(freed)}",
            ))
        } catch (e: Exception) {
            result.error("CLEAN_TEMP_ERROR", e.message, null)
        }
    }

    fun deleteFiles(paths: List<String>): Boolean {
        return try {
            for (path in paths) {
                val file = File(path)
                if (file.exists()) {
                    if (file.isDirectory) {
                        file.deleteRecursively()
                    } else {
                        file.delete()
                    }
                }
            }
            true
        } catch (e: Exception) {
            false
        }
    }

    fun scanDuplicates(result: Result) {
        try {
            val roots = listOf(
                File(Environment.getExternalStorageDirectory()?.absolutePath ?: "/sdcard"),
            )
            // 按文件大小分组
            val sizeMap = mutableMapOf<Long, MutableList<File>>()
            for (root in roots) {
                if (root.exists()) {
                    scanDirForDup(root, sizeMap, maxDepth = 4)
                }
            }

            // 找出大小相同且 MD5 相同的文件组
            val duplicates = mutableListOf<Map<String, Any>>()
            for ((_, files) in sizeMap) {
                if (files.size < 2) continue
                val hashGroups = mutableMapOf<String, MutableList<File>>()
                for (file in files) {
                    try {
                        val hash = md5(file)
                        hashGroups.getOrPut(hash) { mutableListOf() }.add(file)
                    } catch (_: Exception) {
                        // 跳过无法读取的文件
                    }
                }
                for ((_, group) in hashGroups) {
                    if (group.size >= 2) {
                        val size = group[0].length()
                        duplicates.add(mapOf(
                            "sizeBytes" to size,
                            "sizeFormatted" to formatSize(size),
                            "count" to group.size,
                            "files" to group.map { mapOf(
                                "path" to it.absolutePath,
                                "name" to it.name,
                                "lastModified" to it.lastModified(),
                            ) },
                        ))
                    }
                }
            }

            result.success(duplicates)
        } catch (e: Exception) {
            result.error("SCAN_DUPLICATES_ERROR", e.message, null)
        }
    }

    fun getStorageOverview(result: Result) {
        try {
            val dataStat = StatFs(Environment.getDataDirectory().path)
            val totalBytes = dataStat.blockCountLong * dataStat.blockSizeLong
            val freeBytes = dataStat.availableBlocksLong * dataStat.blockSizeLong
            val usedBytes = totalBytes - freeBytes

            result.success(mapOf(
                "totalBytes" to totalBytes,
                "usedBytes" to usedBytes,
                "freeBytes" to freeBytes,
                "percentUsed" to ((usedBytes.toDouble() / totalBytes.toDouble()) * 100.0),
            ))
        } catch (e: Exception) {
            result.error("STORAGE_OVERVIEW_ERROR", e.message, null)
        }
    }

    private fun scanDir(dir: File, results: MutableList<Map<String, Any>>, maxDepth: Int, depth: Int = 0) {
        if (depth > maxDepth) return
        val files = dir.listFiles() ?: return
        for (file in files) {
            if (file.isDirectory) {
                scanDir(file, results, maxDepth, depth + 1)
            } else if (file.length() > 50 * 1024 * 1024) { // > 50MB
                results.add(mapOf(
                    "path" to file.absolutePath,
                    "name" to file.name,
                    "sizeBytes" to file.length(),
                    "sizeFormatted" to formatSize(file.length()),
                    "lastModified" to file.lastModified(),
                ))
            }
        }
    }

    private fun deleteDirContents(dir: File): Long {
        var freed = 0L
        if (dir.isDirectory) {
            dir.listFiles()?.forEach { file ->
                if (file.isDirectory) {
                    freed += deleteDirContents(file)
                }
                freed += file.length()
                file.delete()
            }
        }
        return freed
    }

    private fun formatSize(bytes: Long): String {
        return when {
            bytes >= 1024 * 1024 * 1024 -> String.format("%.1f GB", bytes / (1024.0 * 1024 * 1024))
            bytes >= 1024 * 1024 -> String.format("%.1f MB", bytes / (1024.0 * 1024))
            bytes >= 1024 -> String.format("%.1f KB", bytes / 1024.0)
            else -> "$bytes B"
        }
    }

    private fun scanDirForDup(dir: File, sizeMap: MutableMap<Long, MutableList<File>>, maxDepth: Int, depth: Int = 0) {
        if (depth > maxDepth) return
        val files = dir.listFiles() ?: return
        for (file in files) {
            if (file.isDirectory) {
                // 跳过系统目录和缓存目录
                val name = file.name
                if (name == "Android" || name == "cache" || name == ".thumbnails") continue
                scanDirForDup(file, sizeMap, maxDepth, depth + 1)
            } else if (file.length() > 0) {
                sizeMap.getOrPut(file.length()) { mutableListOf() }.add(file)
            }
        }
    }

    private fun md5(file: File): String {
        val digest = MessageDigest.getInstance("MD5")
        FileInputStream(file).use { fis ->
            val buffer = ByteArray(8192)
            var read: Int
            while (fis.read(buffer).also { read = it } != -1) {
                digest.update(buffer, 0, read)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
