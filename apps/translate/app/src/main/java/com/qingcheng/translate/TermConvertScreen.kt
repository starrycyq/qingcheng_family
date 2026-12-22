package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun TermConvertScreen(navController: NavHostController, categoryName: String?) {
    var search by remember { mutableStateOf("") }
    var selected by remember { mutableStateOf<Term?>(null) }
    
    // 根据分类名找到对应分类
    val category = termCategoriesData.find { it.name == categoryName }
    val categoryTerms = category?.terms ?: termCategoriesData.flatMap { it.terms }
    
    val filteredTerms = if (search.isNotBlank()) {
        categoryTerms.filter { 
            it.abbr.contains(search, ignoreCase = true) || 
            it.full.contains(search, ignoreCase = true) ||
            it.desc.contains(search, ignoreCase = true)
        }
    } else {
        categoryTerms.sortedBy { it.abbr }
    }
    
    FeatureScaffold(
        title = category?.let { "${it.icon} ${it.name}" } ?: "术语翻译",
        navController = navController
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(
                if (category != null) "${category.terms.size} 条术语" else "共 ${categoryTerms.size} 条术语",
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
            
            OutlinedTextField(
                value = search,
                onValueChange = { search = it },
                label = { Text("搜索术语") },
                placeholder = { Text("输入缩写、全称或关键词") },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true
            )
            
            Text(
                "当前显示 ${filteredTerms.size} 条",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
            
            LazyColumn(
                modifier = Modifier.weight(1f),
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                items(filteredTerms) { term ->
                    Card(
                        onClick = { selected = if (selected == term) null else term },
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Column(modifier = Modifier.padding(12.dp)) {
                            Row(
                                horizontalArrangement = Arrangement.spacedBy(8.dp),
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Text(term.abbr, style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.primary)
                                Text("·", color = MaterialTheme.colorScheme.onSurfaceVariant)
                                Text(term.full, style = MaterialTheme.typography.bodyMedium)
                            }
                            if (selected == term) {
                                Spacer(modifier = Modifier.height(8.dp))
                                Surface(
                                    color = MaterialTheme.colorScheme.secondaryContainer,
                                    shape = MaterialTheme.shapes.small
                                ) {
                                    Text(
                                        "💡 ${term.desc}",
                                        modifier = Modifier.padding(8.dp),
                                        style = MaterialTheme.typography.bodyMedium
                                    )
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
