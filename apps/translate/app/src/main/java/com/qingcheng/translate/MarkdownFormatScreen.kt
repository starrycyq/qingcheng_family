package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

@Composable
fun MarkdownFormatScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    var output by remember { mutableStateOf("") }
    
    fun format() {
        val lines = input.lines()
        val result = StringBuilder()
        var i = 0
        while (i < lines.size) {
            val line = lines[i].trim()
            when {
                line.isEmpty() -> { result.append("\n"); i++ }
                line.matches(Regex("^\\d+[\\.、．].*")) -> {
                    val match = Regex("^(\\d+)[\\.、．]\\s*(.*)").find(line)
                    if (match != null) result.append("${match.groupValues[1]}. ${match.groupValues[2]}\n")
                    i++
                }
                line.startsWith("-") || line.startsWith("•") || line.startsWith("·") -> {
                    result.append("- ${line.removePrefix("-").removePrefix("•").removePrefix("·").trim()}\n")
                    i++
                }
                line.length < 20 && i > 0 && lines[i-1].isBlank() && (i+1 < lines.size && lines[i+1].isBlank()) -> {
                    result.append("## $line\n\n")
                    i++
                }
                else -> { result.append("$line\n"); i++ }
            }
        }
        output = result.toString().trim()
    }
    
    FeatureScaffold("智能排版", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            OutlinedTextField(
                value = input,
                onValueChange = { input = it; format() },
                label = { Text("输入乱乱的文本") },
                modifier = Modifier.fillMaxWidth().weight(1f)
            )
            OutlinedTextField(
                value = output,
                onValueChange = {},
                readOnly = true,
                label = { Text("格式化结果") },
                modifier = Modifier.fillMaxWidth().weight(1f)
            )
        }
    }
}