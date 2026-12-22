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
fun PinyinToolScreen(navController: NavHostController) {
    var mode by remember { mutableStateOf(0) } // 0=拼音纠错, 1=汉字注音
    var input by remember { mutableStateOf("") }
    val clipboardManager = LocalClipboardManager.current
    
    // 拼音纠错结果
    val pinyinResults = remember(input) {
        if (mode == 0 && input.isNotBlank()) {
            pinyinToHanzi(input)
        } else {
            emptyList()
        }
    }
    
    // 汉字注音结果
    val hanziResults = remember(input) {
        if (mode == 1 && input.isNotBlank()) {
            lookupHanziBatch(input)
        } else {
            emptyList()
        }
    }
    
    val hanziFoundCount = hanziResults.count { it.second != null }
    
    FeatureScaffold("拼音工具", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            // 模式切换
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                FilterChip(
                    selected = mode == 0,
                    onClick = { mode = 0; input = "" },
                    label = { Text("拼音 → 汉字") },
                    modifier = Modifier.weight(1f)
                )
                FilterChip(
                    selected = mode == 1,
                    onClick = { mode = 1; input = "" },
                    label = { Text("汉字 → 读音") },
                    modifier = Modifier.weight(1f)
                )
            }
            
            // 输入框
            OutlinedTextField(
                value = input,
                onValueChange = { 
                    input = if (mode == 0) {
                        it.lowercase().filter { c -> c.isLetter() || c == ' ' }
                    } else {
                        it
                    }
                },
                label = { 
                    Text(if (mode == 0) "输入拼音" else "输入/粘贴汉字") 
                },
                placeholder = { 
                    Text(if (mode == 0) "如: nihao, woaini" else "粘贴或手写输入要查的字") 
                },
                modifier = Modifier.fillMaxWidth(),
                maxLines = 3
            )
            
            // === 拼音纠错模式 ===
            if (mode == 0) {
                if (input.isNotBlank() && pinyinResults.isNotEmpty()) {
                    HorizontalDivider()
                    Text("转换结果", style = MaterialTheme.typography.titleMedium)
                    
                    LazyColumn(
                        modifier = Modifier.weight(1f),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        items(pinyinResults) { result ->
                            Card(modifier = Modifier.fillMaxWidth()) {
                                Row(
                                    modifier = Modifier.fillMaxWidth().padding(16.dp),
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Text(result, style = MaterialTheme.typography.headlineSmall, color = MaterialTheme.colorScheme.primary)
                                    IconButton(onClick = { clipboardManager.setText(AnnotatedString(result)) }) {
                                        Icon(Icons.Default.ContentCopy, "复制")
                                    }
                                }
                            }
                        }
                    }
                }
                
                if (input.isBlank()) {
                    HorizontalDivider()
                    Text("试试这些", style = MaterialTheme.typography.titleMedium)
                    
                    val examples = listOf(
                        "nihao" to "你好",
                        "woaini" to "我爱你",
                        "zhuangb" to "装逼",
                        "chifanlema" to "吃饭了吗",
                        "wanan" to "晚安"
                    )
                    
                    LazyColumn(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        items(examples) { (py, han) ->
                            Card(modifier = Modifier.fillMaxWidth(), onClick = { input = py }) {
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
            
            // === 汉字注音模式 ===
            if (mode == 1) {
                if (input.isNotBlank()) {
                    HorizontalDivider()
                    
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Text("查询结果", style = MaterialTheme.typography.titleMedium)
                        Text("找到 $hanziFoundCount/${hanziResults.size} 个", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    
                    LazyColumn(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        items(hanziResults) { (char, info) ->
                            Card(modifier = Modifier.fillMaxWidth()) {
                                if (info != null) {
                                    Column(modifier = Modifier.padding(12.dp)) {
                                        Row(
                                            modifier = Modifier.fillMaxWidth(),
                                            horizontalArrangement = Arrangement.SpaceBetween,
                                            verticalAlignment = Alignment.CenterVertically
                                        ) {
                                            Text(char, style = MaterialTheme.typography.headlineMedium, color = MaterialTheme.colorScheme.primary)
                                            IconButton(onClick = { clipboardManager.setText(AnnotatedString(info.pinyin)) }) {
                                                Icon(Icons.Default.ContentCopy, "复制拼音", modifier = Modifier.size(20.dp))
                                            }
                                        }
                                        
                                        Spacer(modifier = Modifier.height(4.dp))
                                        
                                        Surface(
                                            color = MaterialTheme.colorScheme.primaryContainer,
                                            shape = MaterialTheme.shapes.small
                                        ) {
                                            Text(" ${info.pinyin} ", modifier = Modifier.padding(4.dp), style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.onPrimaryContainer)
                                        }
                                        
                                        Spacer(modifier = Modifier.height(8.dp))
                                        Text(info.meaning, style = MaterialTheme.typography.bodyMedium)
                                        
                                        if (info.example.isNotBlank()) {
                                            Spacer(modifier = Modifier.height(4.dp))
                                            Text("例：${info.example}", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                        }
                                    }
                                } else {
                                    Row(
                                        modifier = Modifier.fillMaxWidth().padding(12.dp),
                                        horizontalArrangement = Arrangement.SpaceBetween,
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        Text(char, style = MaterialTheme.typography.headlineMedium)
                                        Text("暂无收录", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                }
                            }
                        }
                    }
                }
                
                if (input.isBlank()) {
                    HorizontalDivider()
                    Text("试试这些难读字", style = MaterialTheme.typography.titleMedium)
                    
                    val examples = listOf(
                        "饕餮" to "tāo tiè - 贪吃怪兽",
                        "耄耋" to "mào dié - 八九十岁",
                        "魑魅魍魉" to "chī mèi wǎng liǎng",
                        "蚌埠" to "bèng bù - 安徽地名"
                    )
                    
                    LazyColumn(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        items(examples) { (chars, pinyin) ->
                            Card(modifier = Modifier.fillMaxWidth(), onClick = { input = chars }) {
                                Row(
                                    modifier = Modifier.fillMaxWidth().padding(12.dp),
                                    horizontalArrangement = Arrangement.SpaceBetween
                                ) {
                                    Text(chars, style = MaterialTheme.typography.titleMedium)
                                    Text(pinyin, style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
