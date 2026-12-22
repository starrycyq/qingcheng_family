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
fun HanziPinyinScreen(navController: NavHostController) {
    var input by remember { mutableStateOf("") }
    val clipboardManager = LocalClipboardManager.current
    
    val results = remember(input) {
        if (input.isBlank()) emptyList()
        else lookupHanziBatch(input)
    }
    
    // 统计找到的数量
    val foundCount = results.count { it.second != null }
    
    FeatureScaffold("汉字注音", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text("输入汉字，查询读音和解释", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text("支持生僻字、多音字、姓氏、地名", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            
            OutlinedTextField(
                value = input,
                onValueChange = { input = it },
                label = { Text("输入汉字") },
                placeholder = { Text("粘贴或输入要查询的字") },
                modifier = Modifier.fillMaxWidth(),
                maxLines = 3
            )
            
            if (input.isNotBlank()) {
                HorizontalDivider()
                
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("查询结果", style = MaterialTheme.typography.titleMedium)
                    Text(
                        "找到 $foundCount/${results.size} 个",
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
                
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    items(results) { (char, info) ->
                        Card(
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            if (info != null) {
                                Column(
                                    modifier = Modifier.padding(12.dp)
                                ) {
                                    Row(
                                        modifier = Modifier.fillMaxWidth(),
                                        horizontalArrangement = Arrangement.SpaceBetween,
                                        verticalAlignment = Alignment.CenterVertically
                                    ) {
                                        Text(
                                            char,
                                            style = MaterialTheme.typography.headlineMedium,
                                            color = MaterialTheme.colorScheme.primary
                                        )
                                        Row(
                                            horizontalArrangement = Arrangement.spacedBy(4.dp)
                                        ) {
                                            IconButton(
                                                onClick = { clipboardManager.setText(AnnotatedString(info.pinyin)) }
                                            ) {
                                                Icon(Icons.Default.ContentCopy, contentDescription = "复制拼音", modifier = Modifier.size(20.dp))
                                            }
                                        }
                                    }
                                    
                                    Spacer(modifier = Modifier.height(4.dp))
                                    
                                    // 拼音
                                    Surface(
                                        color = MaterialTheme.colorScheme.primaryContainer,
                                        shape = MaterialTheme.shapes.small
                                    ) {
                                        Text(
                                            " ${info.pinyin} ",
                                            modifier = Modifier.padding(4.dp),
                                            style = MaterialTheme.typography.titleMedium,
                                            color = MaterialTheme.colorScheme.onPrimaryContainer
                                        )
                                    }
                                    
                                    Spacer(modifier = Modifier.height(8.dp))
                                    
                                    // 解释
                                    Text(
                                        info.meaning,
                                        style = MaterialTheme.typography.bodyMedium
                                    )
                                    
                                    // 例词
                                    if (info.example.isNotBlank()) {
                                        Spacer(modifier = Modifier.height(4.dp))
                                        Text(
                                            "例：${info.example}",
                                            style = MaterialTheme.typography.bodySmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant
                                        )
                                    }
                                }
                            } else {
                                Row(
                                    modifier = Modifier.fillMaxWidth().padding(12.dp),
                                    horizontalArrangement = Arrangement.SpaceBetween,
                                    verticalAlignment = Alignment.CenterVertically
                                ) {
                                    Text(
                                        char,
                                        style = MaterialTheme.typography.headlineMedium
                                    )
                                    Text(
                                        "暂无收录",
                                        style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            }
                        }
                    }
                }
            }
            
            // 示例
            if (input.isBlank()) {
                HorizontalDivider()
                Text("试试这些难读字", style = MaterialTheme.typography.titleMedium)
                
                val examples = listOf(
                    "饕餮" to "tāo tiè - 贪吃怪兽",
                    "耄耋" to "mào dié - 八九十岁",
                    "魑魅魍魉" to "chī mèi wǎng liǎng",
                    "氤氲" to "yīn yūn - 烟云弥漫",
                    "囧" to "jiǒng - 网络表情",
                    "赟" to "yūn - 美好(人名常用)"
                )
                
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    items(examples) { (chars, pinyin) ->
                        Card(
                            modifier = Modifier.fillMaxWidth(),
                            onClick = { input = chars }
                        ) {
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
