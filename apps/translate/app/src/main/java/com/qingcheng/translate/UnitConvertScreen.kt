package com.qingcheng.translate

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

data class UnitCategory(
    val name: String,
    val icon: String,
    val units: List<UnitItem>
)

data class UnitItem(
    val name: String,
    val symbol: String,
    val toBase: (Double) -> Double,
    val fromBase: (Double) -> Double
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun UnitConvertScreen(navController: NavHostController) {
    val categories = listOf(
        UnitCategory("温度", "🌡️", listOf(
            UnitItem("摄氏", "°C", { it }, { it }),
            UnitItem("华氏", "°F", { (it - 32) * 5 / 9 }, { it * 9 / 5 + 32 }),
            UnitItem("开尔文", "K", { it - 273.15 }, { it + 273.15 })
        )),
        UnitCategory("长度", "📏", listOf(
            UnitItem("毫米", "mm", { it / 1000 }, { it * 1000 }),
            UnitItem("厘米", "cm", { it / 100 }, { it * 100 }),
            UnitItem("寸", "寸", { it * 0.0333 }, { it / 0.0333 }),
            UnitItem("英寸", "in", { it * 0.0254 }, { it / 0.0254 }),
            UnitItem("尺", "尺", { it * 0.333 }, { it / 0.333 }),
            UnitItem("米", "m", { it }, { it }),
            UnitItem("丈", "丈", { it * 3.333 }, { it / 3.333 }),
            UnitItem("英尺", "ft", { it * 0.3048 }, { it / 0.3048 }),
            UnitItem("码", "yd", { it * 0.9144 }, { it / 0.9144 }),
            UnitItem("里", "里", { it * 500 }, { it / 500 }),
            UnitItem("公里", "km", { it * 1000 }, { it / 1000 }),
            UnitItem("英里", "mi", { it * 1609.34 }, { it / 1609.34 }),
            UnitItem("海里", "nmi", { it * 1852 }, { it / 1852 }),
            UnitItem("微米", "μm", { it / 1000000 }, { it * 1000000 })
        )),
        UnitCategory("重量", "⚖️", listOf(
            UnitItem("毫克", "mg", { it / 1000000 }, { it * 1000000 }),
            UnitItem("钱", "钱", { it * 0.005 }, { it / 0.005 }),
            UnitItem("克", "g", { it / 1000 }, { it * 1000 }),
            UnitItem("两", "两", { it * 0.05 }, { it / 0.05 }),
            UnitItem("盎司", "oz", { it * 0.0283495 }, { it / 0.0283495 }),
            UnitItem("斤", "斤", { it * 0.5 }, { it / 0.5 }),
            UnitItem("千克", "kg", { it }, { it }),
            UnitItem("磅", "lb", { it * 0.453592 }, { it / 0.453592 }),
            UnitItem("吨", "t", { it * 1000 }, { it / 1000 }),
            UnitItem("克拉", "ct", { it * 0.0002 }, { it / 0.0002 })
        )),
        UnitCategory("面积", "📐", listOf(
            UnitItem("平方厘米", "cm²", { it / 10000 }, { it * 10000 }),
            UnitItem("平方英寸", "in²", { it * 0.000645 }, { it / 0.000645 }),
            UnitItem("分", "分", { it * 66.667 }, { it / 66.667 }),
            UnitItem("平方米", "m²", { it }, { it }),
            UnitItem("平方英尺", "ft²", { it * 0.092903 }, { it / 0.092903 }),
            UnitItem("亩", "亩", { it * 666.667 }, { it / 666.667 }),
            UnitItem("公顷", "ha", { it * 10000 }, { it / 10000 }),
            UnitItem("英亩", "ac", { it * 4046.86 }, { it / 4046.86 }),
            UnitItem("平方公里", "km²", { it * 1000000 }, { it / 1000000 })
        )),
        UnitCategory("体积", "🧊", listOf(
            UnitItem("毫升", "mL", { it / 1000000 }, { it * 1000000 }),
            UnitItem("液盎司", "fl oz", { it * 0.0000295735 }, { it / 0.0000295735 }),
            UnitItem("立方厘米", "cm³", { it / 1000000 }, { it * 1000000 }),
            UnitItem("品脱", "pt", { it * 0.000473176 }, { it / 0.000473176 }),
            UnitItem("升", "L", { it / 1000 }, { it * 1000 }),
            UnitItem("夸脱", "qt", { it * 0.000946353 }, { it / 0.000946353 }),
            UnitItem("加仑(美)", "gal", { it * 0.00378541 }, { it / 0.00378541 }),
            UnitItem("立方米", "m³", { it }, { it })
        )),
        UnitCategory("时间", "⏱️", listOf(
            UnitItem("微秒", "μs", { it / 1000000 }, { it * 1000000 }),
            UnitItem("毫秒", "ms", { it / 1000 }, { it * 1000 }),
            UnitItem("秒", "s", { it }, { it }),
            UnitItem("分钟", "min", { it * 60 }, { it / 60 }),
            UnitItem("小时", "h", { it * 3600 }, { it / 3600 }),
            UnitItem("天", "天", { it * 24 * 3600 }, { it / (24 * 3600) }),
            UnitItem("周", "周", { it * 7 * 24 * 3600 }, { it / (7 * 24 * 3600) }),
            UnitItem("月", "月", { it * 30.44 * 24 * 3600 }, { it / (30.44 * 24 * 3600) }),
            UnitItem("年", "年", { it * 365.25 * 24 * 3600 }, { it / (365.25 * 24 * 3600) })
        )),
        UnitCategory("速度", "🚀", listOf(
            UnitItem("米/秒", "m/s", { it }, { it }),
            UnitItem("公里/时", "km/h", { it / 3.6 }, { it * 3.6 }),
            UnitItem("节", "kn", { it * 0.514444 }, { it / 0.514444 }),
            UnitItem("英里/时", "mph", { it * 0.44704 }, { it / 0.44704 }),
            UnitItem("马赫", "Ma", { it * 340.29 }, { it / 340.29 }),
            UnitItem("光速", "c", { it * 299792458 }, { it / 299792458 })
        )),
        UnitCategory("数据", "💾", listOf(
            UnitItem("位", "bit", { it / 8 }, { it * 8 }),
            UnitItem("字节", "B", { it }, { it }),
            UnitItem("KB", "KB", { it * 1024 }, { it / 1024.0 }),
            UnitItem("MB", "MB", { it * 1024 * 1024 }, { it / (1024.0 * 1024) }),
            UnitItem("GB", "GB", { it * 1024 * 1024 * 1024 }, { it / (1024.0 * 1024 * 1024) }),
            UnitItem("TB", "TB", { it * 1024 * 1024 * 1024 * 1024 }, { it / (1024.0 * 1024 * 1024 * 1024) })
        ))
    )
    
    var selectedCategory by remember { mutableStateOf(categories[0]) }
    var selectedUnit by remember { mutableStateOf(categories[0].units[0]) }
    var inputValue by remember { mutableStateOf("") }
    var catExpanded by remember { mutableStateOf(false) }
    var unitExpanded by remember { mutableStateOf(false) }
    
    val results = remember(inputValue, selectedUnit, selectedCategory) {
        if (inputValue.isBlank()) emptyList()
        else {
            val value = inputValue.toDoubleOrNull() ?: return@remember emptyList()
            val baseValue = selectedUnit.toBase(value)
            selectedCategory.units.map { unit ->
                val converted = unit.fromBase(baseValue)
                val formatted = when {
                    converted == 0.0 -> "0"
                    converted < 0.0001 || converted > 100000000 -> String.format("%.2e", converted)
                    else -> String.format("%.4f", converted).trimEnd('0').trimEnd('.')
                }
                unit to formatted
            }
        }
    }
    
    FeatureScaffold("单位转换", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text("输入数值，一键查看所有换算结果", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            
            ExposedDropdownMenuBox(
                expanded = catExpanded,
                onExpandedChange = { catExpanded = it }
            ) {
                OutlinedTextField(
                    value = "${selectedCategory.icon} ${selectedCategory.name}",
                    onValueChange = {},
                    readOnly = true,
                    label = { Text("类别") },
                    trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = catExpanded) },
                    modifier = Modifier.fillMaxWidth().menuAnchor()
                )
                ExposedDropdownMenu(expanded = catExpanded, onDismissRequest = { catExpanded = false }) {
                    categories.forEach { cat ->
                        DropdownMenuItem(
                            text = { Text("${cat.icon} ${cat.name}") },
                            onClick = {
                                selectedCategory = cat
                                selectedUnit = cat.units[0]
                                catExpanded = false
                            }
                        )
                    }
                }
            }
            
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                OutlinedTextField(
                    value = inputValue,
                    onValueChange = { inputValue = it.filter { c -> c.isDigit() || c == '.' } },
                    label = { Text("数值") },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                    modifier = Modifier.weight(2f),
                    singleLine = true
                )
                
                ExposedDropdownMenuBox(
                    expanded = unitExpanded,
                    onExpandedChange = { unitExpanded = it },
                    modifier = Modifier.weight(1f)
                ) {
                    OutlinedTextField(
                        value = selectedUnit.symbol,
                        onValueChange = {},
                        readOnly = true,
                        label = { Text("单位") },
                        trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = unitExpanded) },
                        modifier = Modifier.menuAnchor()
                    )
                    ExposedDropdownMenu(expanded = unitExpanded, onDismissRequest = { unitExpanded = false }) {
                        selectedCategory.units.forEach { unit ->
                            DropdownMenuItem(
                                text = { Text("${unit.name} (${unit.symbol})") },
                                onClick = { selectedUnit = unit; unitExpanded = false }
                            )
                        }
                    }
                }
            }
            
            if (results.isNotEmpty()) {
                HorizontalDivider()
                Text("换算结果", style = MaterialTheme.typography.titleMedium)
                
                LazyColumn(
                    modifier = Modifier.weight(1f),
                    verticalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    items(results) { (unit, value) ->
                        val isSource = unit == selectedUnit
                        Card(
                            modifier = Modifier.fillMaxWidth(),
                            colors = CardDefaults.cardColors(
                                containerColor = if (isSource) MaterialTheme.colorScheme.primaryContainer
                                else MaterialTheme.colorScheme.surface
                            )
                        ) {
                            Row(
                                modifier = Modifier.fillMaxWidth().padding(12.dp),
                                horizontalArrangement = Arrangement.SpaceBetween,
                                verticalAlignment = Alignment.CenterVertically
                            ) {
                                Column {
                                    Text(unit.name, style = MaterialTheme.typography.bodyLarge)
                                    Text(unit.symbol, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                                Text(
                                    value,
                                    style = MaterialTheme.typography.titleLarge,
                                    color = if (isSource) MaterialTheme.colorScheme.onPrimaryContainer
                                    else MaterialTheme.colorScheme.onSurface
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}