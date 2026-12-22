package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ChineseConvertScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    var output by remember { mutableStateOf("") }
    var mode by remember { mutableStateOf("简体 → 繁体") }
    
    val modes = listOf("简体 → 繁体", "繁体 → 简体")
    
    fun convert() {
        output = try {
            when (mode) {
                "简体 → 繁体" -> com.github.houbb.opencc4j.util.ZhConverterUtil.toTraditional(input)
                "繁体 → 简体" -> com.github.houbb.opencc4j.util.ZhConverterUtil.toSimple(input)
                else -> input
            }
        } catch (e: Exception) {
            "错误: ${e.message}"
        }
    }
    
    FeatureScaffold("简繁转换", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            var expanded by remember { mutableStateOf(false) }
            ExposedDropdownMenuBox(
                expanded = expanded,
                onExpandedChange = { expanded = it }
            ) {
                OutlinedTextField(
                    value = mode,
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("模式") },
                    modifier = Modifier.fillMaxWidth().menuAnchor()
                )
                ExposedDropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                    modes.forEach { m ->
                        DropdownMenuItem(text = { Text(m) }, onClick = { mode = m; expanded = false; convert() })
                    }
                }
            }
            
            OutlinedTextField(
                value = input,
                onValueChange = { input = it; convert() },
                label = { Text("输入") },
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