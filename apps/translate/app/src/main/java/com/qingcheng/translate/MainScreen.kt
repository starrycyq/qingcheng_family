package com.qingcheng.translate

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable

data class Feature(
    val route: String,
    val title: String,
    val subtitle: String,
    val icon: ImageVector,
    val color: androidx.compose.ui.graphics.Color
)

@Composable
fun MainScreen(navController: NavHostController) {
    val features = listOf(
        Feature("unit", "单位转换", "温度/长度/重量/时间等", Icons.Default.Straighten, androidx.compose.ui.graphics.Color(0xFF4CAF50)),
        Feature("encode", "解码工具", "Base64/URL/摩斯密码", Icons.Default.LockOpen, androidx.compose.ui.graphics.Color(0xFFFF9800)),
        Feature("color", "配色转换", "HEX/RGB/取色", Icons.Default.Palette, androidx.compose.ui.graphics.Color(0xFFE91E63)),
        Feature("pinyin", "拼音工具", "拼音↔汉字双向转换", Icons.Default.AutoFixHigh, androidx.compose.ui.graphics.Color(0xFF009688)),
        Feature("markdown", "智能排版", "乱文→整洁Markdown", Icons.Default.Article, androidx.compose.ui.graphics.Color(0xFF2196F3)),
        Feature("chinese", "简繁转换", "简体↔繁体", Icons.Default.Translate, androidx.compose.ui.graphics.Color(0xFF9C27B0)),
        Feature("term", "术语翻译", "441条黑话→人话", Icons.Default.School, androidx.compose.ui.graphics.Color(0xFF00BCD4)),
        Feature("classical", "文言翻译", "文言↔白话", Icons.Default.MenuBook, androidx.compose.ui.graphics.Color(0xFF795548))
    )
    
    NavHost(navController = navController, startDestination = "home") {
        composable("home") {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(horizontal = 16.dp)
                    .padding(top = 32.dp, bottom = 16.dp),
                horizontalAlignment = Alignment.CenterHorizontally
            ) {
                // 艺术字标题
                Text(
                    "清诚翻译",
                    style = MaterialTheme.typography.displaySmall,
                    color = MaterialTheme.colorScheme.primary
                )
                
                Spacer(modifier = Modifier.height(8.dp))
                
                // 新 slogan
                Text(
                    "万能转换器 · 一切皆可译",
                    style = MaterialTheme.typography.bodyLarge,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                
                Spacer(modifier = Modifier.height(24.dp))
                
                // 功能卡片
                features.chunked(2).forEach { row ->
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        horizontalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        row.forEach { feature ->
                            Card(
                                modifier = Modifier.weight(1f).height(100.dp).clickable { navController.navigate(feature.route) },
                                colors = CardDefaults.cardColors(containerColor = feature.color.copy(alpha = 0.1f))
                            ) {
                                Column(
                                    modifier = Modifier.fillMaxSize().padding(12.dp),
                                    verticalArrangement = Arrangement.Center
                                ) {
                                    Icon(feature.icon, contentDescription = feature.title, tint = feature.color, modifier = Modifier.size(28.dp))
                                    Spacer(modifier = Modifier.height(4.dp))
                                    Text(feature.title, style = MaterialTheme.typography.titleMedium, color = feature.color)
                                    Text(feature.subtitle, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                            }
                        }
                        if (row.size == 1) {
                            Spacer(modifier = Modifier.weight(1f))
                        }
                    }
                    Spacer(modifier = Modifier.height(12.dp))
                }
            }
        }
        composable("unit") { UnitConvertScreen(navController) }
        composable("encode") { EncodeScreen(navController) }
        composable("color") { ColorConvertScreen(navController) }
        composable("pinyin") { PinyinToolScreen(navController) }
        composable("markdown") { MarkdownFormatScreen(navController) }
        composable("chinese") { ChineseConvertScreen(navController) }
        composable("term") { TermCategoryScreen(navController) }
        composable("term/{category}") { backStackEntry ->
            val category = backStackEntry.arguments?.getString("category")
            TermConvertScreen(navController, category)
        }
        composable("classical") { ClassicalConvertScreen(navController) }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FeatureScaffold(
    title: String,
    navController: NavHostController,
    content: @Composable (PaddingValues) -> Unit
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(title) },
                navigationIcon = {
                    IconButton(onClick = { navController.popBackStack() }) {
                        Icon(Icons.Default.ArrowBack, "返回")
                    }
                }
            )
        }
    ) { padding ->
        content(padding)
    }
}
