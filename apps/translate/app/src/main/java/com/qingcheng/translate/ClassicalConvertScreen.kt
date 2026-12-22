package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

private val classicalDict = mapOf(
    "吾" to "我", "汝" to "你", "尔" to "你",
    "之" to "的", "乎" to "吗", "者" to "…的人",
    "也" to "是", "矣" to "了", "焉" to "了",
    "曰" to "说", "云" to "说", "谓" to "说",
    "何" to "什么", "孰" to "谁", "安" to "怎么",
    "乃" to "是/于是", "遂" to "于是", "因" to "因此",
    "虽" to "虽然", "然" to "但是/这样", "盖" to "大概/因为",
    "若" to "如果", "如" to "像/如果", "则" to "那么",
    "以" to "用/因为", "为" to "被/为了", "于" to "在/向",
    "其" to "它/那", "此" to "这", "彼" to "那"
)

@Composable
fun ClassicalConvertScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    var output by remember { mutableStateOf("") }
    var mode by remember { mutableStateOf("文言 → 白话") }
    
    fun convert() {
        output = when (mode) {
            "文言 → 白话" -> {
                var result = input
                classicalDict.forEach { (key, value) -> result = result.replace(key, "[$value]") }
                result
            }
            "白话 → 文言" -> {
                var result = input
                classicalDict.forEach { (key, value) ->
                    value.split("/").forEach { v -> result = result.replace(v, key) }
                }
                result
            }
            else -> input
        }
    }
    
    FeatureScaffold("文言翻译", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(16.dp)
        ) {
            Text("内置词典：${classicalDict.size} 个常用字", style = MaterialTheme.typography.bodySmall)
            
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilterChip(
                    selected = mode == "文言 → 白话",
                    onClick = { mode = "文言 → 白话"; convert() },
                    label = { Text("文言 → 白话") }
                )
                FilterChip(
                    selected = mode == "白话 → 文言",
                    onClick = { mode = "白话 → 文言"; convert() },
                    label = { Text("白话 → 文言") }
                )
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