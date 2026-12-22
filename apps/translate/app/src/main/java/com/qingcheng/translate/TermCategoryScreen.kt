package com.qingcheng.translate

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

@Composable
fun TermCategoryScreen(navController: NavHostController) {
    FeatureScaffold("术语翻译", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text("选择领域，查看该领域的黑话翻译", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            Text("共 441 条术语", style = MaterialTheme.typography.titleMedium)
            
            LazyColumn(
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(termCategoryInfo) { category ->
                    Card(
                        modifier = Modifier.fillMaxWidth().clickable {
                            navController.navigate("term/${category.name}")
                        },
                        colors = CardDefaults.cardColors(
                            containerColor = category.color.copy(alpha = 0.1f)
                        )
                    ) {
                        Row(
                            modifier = Modifier.fillMaxWidth().padding(16.dp),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Row(
                                horizontalArrangement = Arrangement.spacedBy(12.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(category.icon, style = MaterialTheme.typography.headlineMedium)
                                Column {
                                    Text(category.name, style = MaterialTheme.typography.titleMedium, color = category.color)
                                    Text("${category.count} 条术语", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                            Icon(
                                Icons.Default.ChevronRight,
                                contentDescription = "进入",
                                tint = category.color
                            )
                        }
                    }
                }
            }
        }
    }
}