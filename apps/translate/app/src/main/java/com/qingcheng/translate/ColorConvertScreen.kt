package com.qingcheng.translate

import android.graphics.Bitmap
import android.graphics.Color
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.navigation.NavHostController

private val presetColors = listOf(
    "经典红" to 0xFFF44336, "经典橙" to 0xFFFF9800, "经典黄" to 0xFFFFEB3B,
    "经典绿" to 0xFF4CAF50, "经典青" to 0xFF00BCD4, "经典蓝" to 0xFF2196F3,
    "经典紫" to 0xFF9C27B0, "经典粉" to 0xFFE91E63, "深灰" to 0xFF424242,
    "纯白" to 0xFFFFFFFF, "纯黑" to 0xFF000000,
    "中国红" to 0xFFE60000, "朱砂" to 0xFFFF4C00, "杏黄" to 0xFFFF8C00,
    "鹅黄" to 0xFFFFF143, "柳绿" to 0xFF7BCFA6, "竹青" to 0xFF789262,
    "靛蓝" to 0xFF064279, "黛紫" to 0xFF574266, "月白" to 0xFFD6ECF0, "玄色" to 0xFF622A1D
)

@OptIn(ExperimentalMaterial3Api::class, ExperimentalFoundationApi::class)
@Composable
fun ColorConvertScreen(navController: NavHostController) {
    var hex by remember { mutableStateOf("#3B82F6") }
    var r by remember { mutableStateOf(59) }
    var g by remember { mutableStateOf(130) }
    var b by remember { mutableStateOf(246) }
    var selectedColor by remember { mutableStateOf(android.graphics.Color.parseColor("#3B82F6")) }
    var selectedImage by remember { mutableStateOf<Bitmap?>(null) }
    var colorHistory by remember { mutableStateOf(listOf<Int>()) }
    
    val context = LocalContext.current
    
    fun setColor(color: Int) {
        selectedColor = color
        r = Color.red(color)
        g = Color.green(color)
        b = Color.blue(color)
        hex = "#%02X%02X%02X".format(r, g, b)
        if (color !in colorHistory) {
            colorHistory = (listOf(color) + colorHistory).take(10)
        }
    }
    
    val imagePicker = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri: Uri? ->
        uri?.let {
            try {
                val inputStream = context.contentResolver.openInputStream(uri)
                val bitmap = android.graphics.BitmapFactory.decodeStream(inputStream)
                inputStream?.close()
                selectedImage = bitmap?.copy(Bitmap.Config.ARGB_8888, false)
            } catch (e: Exception) {}
        }
    }
    
    FeatureScaffold("配色转换", navController) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(10.dp)
        ) {
            Text("从图片取色 / 手动调整 / 预设选择", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
            
            Box(
                modifier = Modifier.fillMaxWidth().height(80.dp).clip(RoundedCornerShape(12.dp))
                    .background(androidx.compose.ui.graphics.Color(selectedColor))
            ) {
                Row(
                    modifier = Modifier.align(Alignment.BottomEnd).padding(8.dp),
                    horizontalArrangement = Arrangement.spacedBy(4.dp)
                ) {
                    FilledIconButton(onClick = { imagePicker.launch("image/*") }, modifier = Modifier.size(40.dp)) {
                        Icon(Icons.Default.Image, contentDescription = "从图片取色")
                    }
                }
            }
            
            OutlinedTextField(
                value = hex,
                onValueChange = { 
                    hex = it
                    try {
                        val clean = it.removePrefix("#")
                        if (clean.length == 6) {
                            setColor(clean.toInt(16) or 0xFF000000.toInt())
                        }
                    } catch (e: Exception) {}
                },
                label = { Text("HEX 颜色代码") },
                trailingIcon = {
                    IconButton(onClick = { }) {
                        Icon(Icons.Default.ContentCopy, "复制")
                    }
                },
                modifier = Modifier.fillMaxWidth()
            )
            
            Text("RGB 调节", style = MaterialTheme.typography.labelLarge)
            Column(verticalArrangement = Arrangement.spacedBy(2.dp)) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("R", modifier = Modifier.width(20.dp), color = androidx.compose.ui.graphics.Color.Red, style = MaterialTheme.typography.labelLarge)
                    Slider(value = r.toFloat(), onValueChange = { setColor(Color.argb(255, it.toInt(), g, b)) }, valueRange = 0f..255f, modifier = Modifier.weight(1f))
                    Text("$r", modifier = Modifier.width(28.dp), style = MaterialTheme.typography.bodySmall)
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("G", modifier = Modifier.width(20.dp), color = androidx.compose.ui.graphics.Color(0xFF4CAF50), style = MaterialTheme.typography.labelLarge)
                    Slider(value = g.toFloat(), onValueChange = { setColor(Color.argb(255, r, it.toInt(), b)) }, valueRange = 0f..255f, modifier = Modifier.weight(1f))
                    Text("$g", modifier = Modifier.width(28.dp), style = MaterialTheme.typography.bodySmall)
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("B", modifier = Modifier.width(20.dp), color = androidx.compose.ui.graphics.Color.Blue, style = MaterialTheme.typography.labelLarge)
                    Slider(value = b.toFloat(), onValueChange = { setColor(Color.argb(255, r, g, it.toInt())) }, valueRange = 0f..255f, modifier = Modifier.weight(1f))
                    Text("$b", modifier = Modifier.width(28.dp), style = MaterialTheme.typography.bodySmall)
                }
            }
            
            if (selectedImage != null) {
                HorizontalDivider()
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("👆 点击图片取色", style = MaterialTheme.typography.titleMedium)
                    TextButton(onClick = { selectedImage = null }) { Text("关闭") }
                }
                Box(
                    modifier = Modifier.fillMaxWidth().height(120.dp).clip(RoundedCornerShape(8.dp))
                        .pointerInput(Unit) {
                            detectTapGestures { offset ->
                                val x = (offset.x * selectedImage!!.width / size.width).toInt().coerceIn(0, selectedImage!!.width - 1)
                                val y = (offset.y * selectedImage!!.height / size.height).toInt().coerceIn(0, selectedImage!!.height - 1)
                                setColor(selectedImage!!.getPixel(x, y))
                            }
                        }
                ) {
                    androidx.compose.foundation.Image(
                        bitmap = selectedImage!!.asImageBitmap(),
                        contentDescription = "点击取色",
                        modifier = Modifier.fillMaxSize()
                    )
                }
            }
            
            HorizontalDivider()
            Text("预设颜色", style = MaterialTheme.typography.labelLarge)
            LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(presetColors) { (name, color) ->
                    Column(horizontalAlignment = Alignment.CenterHorizontally) {
                        Box(
                            modifier = Modifier.size(36.dp).clip(RoundedCornerShape(6.dp))
                                .background(androidx.compose.ui.graphics.Color(color.toInt()))
                                .border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(6.dp))
                                .clickable { setColor(color.toInt()) }
                        )
                        Text(name, style = MaterialTheme.typography.labelSmall, maxLines = 1)
                    }
                }
            }
            
            if (colorHistory.isNotEmpty()) {
                Text("最近使用", style = MaterialTheme.typography.labelLarge)
                LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    items(colorHistory) { color ->
                        Box(
                            modifier = Modifier.size(36.dp).clip(RoundedCornerShape(6.dp))
                                .background(androidx.compose.ui.graphics.Color(color))
                                .border(1.dp, MaterialTheme.colorScheme.outline, RoundedCornerShape(6.dp))
                                .clickable { setColor(color) }
                        )
                    }
                }
            }
        }
    }
}