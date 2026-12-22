package com.qingcheng.translate

import android.util.Base64
import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController
import java.net.URLDecoder
import java.net.URLEncoder

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EncodeScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    var output by remember { mutableStateOf("") }
    var selectedMode by remember { mutableStateOf("链接解码") }
    
    val modes = listOf(
        "链接解码" to "解码 URL 中的 %E4%B8%AD%E6%96%87 等乱码",
        "链接编码" to "编码文字为 URL 格式",
        "Base64解码" to "解码邮件附件名、隐藏信息",
        "Base64编码" to "编码文字为 Base64",
        "十六进制解码" to "如颜色代码、调试信息",
        "十六进制编码" to "将文字转为十六进制",
        "摩斯解码" to "解码摩斯密码 (.-格式)",
        "摩斯编码" to "将文字转为摩斯密码"
    )
    
    val morseCode = mapOf(
        'A' to ".-", 'B' to "-...", 'C' to "-.-.", 'D' to "-..",
        'E' to ".", 'F' to "..-.", 'G' to "--.", 'H' to "....",
        'I' to "..", 'J' to ".---", 'K' to "-.-", 'L' to ".-..",
        'M' to "--", 'N' to "-.", 'O' to "---", 'P' to ".--.",
        'Q' to "--.-", 'R' to ".-.", 'S' to "...", 'T' to "-",
        'U' to "..-", 'V' to "...-", 'W' to ".--", 'X' to "-..-",
        'Y' to "-.--", 'Z' to "--..",
        '0' to "-----", '1' to ".----", '2' to "..---",
        '3' to "...--", '4' to "....-", '5' to ".....",
        '6' to "-....", '7' to "--...", '8' to "---..",
        '9' to "----.",
        ' ' to "/"
    )
    val morseReverse = morseCode.entries.associate { it.value to it.key }
    
    fun convert() {
        output = try {
            when (selectedMode) {
                "链接解码" -> URLDecoder.decode(input, "UTF-8")
                "链接编码" -> URLEncoder.encode(input, "UTF-8")
                "Base64编码" -> Base64.encodeToString(input.toByteArray(), Base64.DEFAULT)
                "Base64解码" -> String(Base64.decode(input, Base64.DEFAULT))
                "十六进制解码" -> input.split(" ").filter { it.isNotEmpty() }.map { it.toInt(16).toByte() }.toByteArray().decodeToString()
                "十六进制编码" -> input.toByteArray().joinToString(" ") { "%02X".format(it) }
                "摩斯编码" -> input.uppercase().map { morseCode[it] ?: it.toString() }.joinToString(" ")
                "摩斯解码" -> input.split(" ").filter { it.isNotEmpty() }.map { morseReverse[it] ?: '?' }.joinToString("")
                else -> input
            }
        } catch (e: Exception) {
            "❌ 错误: ${e.message}"
        }
    }
    
    FeatureScaffold("解码工具", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text("解密各种乱码，让隐藏的信息现形", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            
            var expanded by remember { mutableStateOf(false) }
            ExposedDropdownMenuBox(
                expanded = expanded,
                onExpandedChange = { expanded = it }
            ) {
                OutlinedTextField(
                    value = selectedMode,
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("选择功能") },
                    trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = expanded) },
                    modifier = Modifier.fillMaxWidth().menuAnchor()
                )
                ExposedDropdownMenu(
                    expanded = expanded,
                    onDismissRequest = { expanded = false }
                ) {
                    modes.forEach { (mode, desc) ->
                        DropdownMenuItem(
                            text = { 
                                Column {
                                    Text(mode)
                                    Text(desc, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            },
                            onClick = {
                                selectedMode = mode
                                expanded = false
                                convert()
                            }
                        )
                    }
                }
            }
            
            val desc = modes.find { it.first == selectedMode }?.second ?: ""
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.secondaryContainer)
            ) {
                Text(
                    text = "💡 $desc",
                    modifier = Modifier.padding(12.dp),
                    style = MaterialTheme.typography.bodySmall
                )
            }
            
            OutlinedTextField(
                value = input,
                onValueChange = { 
                    input = it
                    convert()
                },
                label = { Text("输入") },
                placeholder = { Text("粘贴要解码/编码的内容") },
                modifier = Modifier.fillMaxWidth().weight(1f)
            )
            
            OutlinedTextField(
                value = output,
                onValueChange = {},
                readOnly = true,
                label = { Text("结果") },
                modifier = Modifier.fillMaxWidth().weight(1f)
            )
        }
    }
}
