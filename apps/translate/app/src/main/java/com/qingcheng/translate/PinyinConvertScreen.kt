package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalClipboardManager
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PinyinConvertScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    var results by remember { mutableStateOf<List<String>>(emptyList()) }
    val clipboardManager = LocalClipboardManager.current
    
    LaunchedEffect(input) {
        results = if (input.isNotBlank()) {
            pinyinToHanzi(input)
        } else {
            emptyList()
        }
    }
    
    FeatureScaffold("拼音纠错", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text("输入拼音，自动转换为汉字", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text("支持常用词、短语、句子", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            
            OutlinedTextField(
                value = input,
                onValueChange = { input = it.lowercase().filter { c -> c.isLetter() || c == ' ' } },
                label = { Text("输入拼音") },
                placeholder = { Text("如: nihao, woaini, zhuangb") },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true
            )
            
            if (input.isNotBlank()) {
                HorizontalDivider()
                
                Text("转换结果", style = MaterialTheme.typography.titleMedium)
                
                if (results.isNotEmpty()) {
                    LazyColumn(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        items(results) { result ->
                            Card(
                                modifier = Modifier.fillMaxWidth()
                            ) {
                                Row(
                                    modifier = Modifier.fillMaxWidth().padding(16.dp),
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Text(
                                        result,
                                        style = MaterialTheme.typography.headlineSmall,
                                        color = MaterialTheme.colorScheme.primary
                                    )
                                    IconButton(
                                        onClick = { clipboardManager.setText(AnnotatedString(result)) }
                                    ) {
                                        Icon(Icons.Default.ContentCopy, contentDescription = "复制")
                                    }
                                }
                            }
                        }
                    }
                } else {
                    Card(
                        modifier = Modifier.fillMaxWidth(),
                        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
                    ) {
                        Text(
                            "未找到匹配结果，请检查拼音是否正确",
                            modifier = Modifier.padding(16.dp),
                            style = MaterialTheme.typography.bodyMedium
                        )
                    }
                }
            }
            
            // 示例
            if (input.isBlank()) {
                HorizontalDivider()
                Text("试试这些", style = MaterialTheme.typography.titleMedium)
                
                val examples = listOf(
                    "nihao" to "你好",
                    "woaini" to "我爱你",
                    "zhuangb" to "装逼",
                    "chifanlema" to "吃饭了吗",
                    "wanan" to "晚安",
                    "wocao" to "卧槽"
                )
                
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    items(examples) { (py, han) ->
                        Card(
                            modifier = Modifier.fillMaxWidth(),
                            onClick = { input = py }
                        ) {
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(12.dp),
                                horizontalArrangement = Arrangement.SpaceBetween
                            ) {
                                Text(py, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                Text("→", style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                Text(han, style = MaterialTheme.typography.bodyLarge, color = MaterialTheme.colorScheme.primary)
                            }
                        }
                    }
                }
            }
        }
    }
}
