package vn.trolymuavu.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.Image
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.ActionParameters
import androidx.glance.action.actionParametersOf
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.LinearProgressIndicator
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.action.ActionCallback
import androidx.glance.appwidget.action.actionRunCallback
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.ColumnScope
import androidx.glance.layout.ContentScale
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextAlign
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity

/** Colors per docs/03-thiet-ke/phong-cach-giao-dien.md (§2, §8.11). Widgets cannot blur, so a dark layer covers the image. */
private object WidgetColors {
    /** Dark layer over the field photo so white text is readable on every part of it. */
    val shade = Color(0xC7151B0C)
    val text = Color.White
    val textSecondary = Color(0xC7FFFFFF)
    val textMuted = Color(0x8CFFFFFF)
    val lime = Color(0xFFD2F76C)
    val onLime = Color(0xFF1F2410)
    val track = Color(0x33FFFFFF)
    val tile = Color(0x1FFFFFFF)
    val pill = Color(0x29FFFFFF)
    val ok = Color(0xFF84AC64)
    val watch = Color(0xFFE8B04A)
    val act = Color(0xFFE0664A)
    val actTile = Color(0x38E0664A)
    val watchTile = Color(0x33E8B04A)
}

/**
 * "Field photo" widget style: field photo background with a dark overlay like the Today tab, main task in large text with an icon.
 * The widget only draws, never computes: all text and numbers are prepared by lib/platform/widget_snapshot.dart (WidgetKeys).
 * Three sizes (§7.3): 2×2 has the season progress ring; 4×2 has the task, disease and one button; 4×3 adds a progress bar
 * with sowing and harvest marks, 3-day weather and all 3 buttons. Each area opens the right screen: progress bar → season map,
 * task → task card (or the 3 plans at the milestone), disease → disease card. Option buttons run in the background without opening the app.
 */
class TroLyWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    override val sizeMode = SizeMode.Responsive(setOf(SMALL, MEDIUM, LARGE))

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent { Content(currentState()) }
    }

    companion object {
        val SMALL = DpSize(110.dp, 110.dp)
        val MEDIUM = DpSize(250.dp, 110.dp)
        val LARGE = DpSize(250.dp, 200.dp)
    }
}

private fun openUri(target: String): Uri = Uri.parse("trolymuavu://mo?man=" + Uri.encode(target))

/** Widget data read from the app (keys in WidgetKeys). */
private class WidgetData(context: Context, state: HomeWidgetGlanceState) {
    private val p = state.preferences
    private fun s(key: String) = p.getString(key, "") ?: ""

    val title = p.getString("title", null) ?: context.getString(R.string.widget_label)
    val season = s("season")
    val statusText = s("status_text")
    val status = p.getString("status", "noData") ?: "noData"
    val progress = p.getInt("progress", 0)
    val progressText = s("progress_text")
    val dayShort = s("day_short")
    val progressStart = s("progress_start")
    val progressEnd = s("progress_end")
    val task = p.getString("task", null) ?: context.getString(R.string.widget_open_app)
    val taskIcon = s("task_icon")
    val hint = s("task_hint")
    val open = s("open")
    val openLabel = s("open_label")
    val actions = listOf("action_id" to "action_label", "action2_id" to "action2_label", "action3_id" to "action3_label")
        .map { (id, label) -> s(id) to s(label) }
        .filter { (id, label) -> id.isNotEmpty() && label.isNotEmpty() }
    val alert = s("alert")
    val alertOpen = s("alert_open")
    val alertUrgent = p.getBoolean("alert_urgent", false)
    val alertImage = s("alert_image")
    val weather = s("weather").split("|").filter { it.isNotEmpty() }
    val updated = s("updated")
}

@Composable
private fun Content(state: HomeWidgetGlanceState) {
    val context = LocalContext.current
    val d = WidgetData(context, state)
    val size = LocalSize.current
    val wide = size.width >= TroLyWidget.MEDIUM.width
    val large = wide && size.height >= TroLyWidget.LARGE.height

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(26.dp)
            .clickable(actionStartActivity<MainActivity>(context, openUri(d.open))),
    ) {
        Image(
            provider = ImageProvider(R.drawable.widget_nen),
            contentDescription = null,
            contentScale = ContentScale.Crop,
            modifier = GlanceModifier.fillMaxSize(),
        )
        Column(
            modifier = GlanceModifier
                .fillMaxSize()
                .background(WidgetColors.shade)
                .padding(horizontal = 14.dp, vertical = 10.dp),
        ) {
            when {
                large -> Large(context, d)
                wide -> Medium(context, d)
                else -> Small(context, d)
            }
        }
    }
}

/** 4×3 size: every section. */
@Composable
private fun ColumnScope.Large(context: Context, d: WidgetData) {
    // The 4×3 size is only about 200dp tall: keep spacing small so the button row is not cut off at the bottom.
    Header(d, if (d.season.isNotEmpty()) d.season else d.title)
    Spacer(GlanceModifier.height(6.dp))
    TaskRow(context, d, iconSize = 40, textSp = 19)
    Spacer(GlanceModifier.height(6.dp))
    Column(
        modifier = GlanceModifier.fillMaxWidth().clickable(actionStartActivity<MainActivity>(context, openUri("tien_do"))),
    ) {
        Bar(d.progress, 6)
        Spacer(GlanceModifier.height(2.dp))
        Row(modifier = GlanceModifier.fillMaxWidth()) {
            Text(d.progressStart, maxLines = 1, style = style(11, WidgetColors.textMuted), modifier = GlanceModifier.defaultWeight())
            Text(d.progressText, maxLines = 1, style = style(11, WidgetColors.textSecondary, align = TextAlign.Center), modifier = GlanceModifier.defaultWeight())
            Text(d.progressEnd, maxLines = 1, style = style(11, WidgetColors.textMuted, align = TextAlign.End), modifier = GlanceModifier.defaultWeight())
        }
    }
    Spacer(GlanceModifier.height(6.dp))
    Row(modifier = GlanceModifier.fillMaxWidth()) {
        if (d.alert.isNotEmpty()) {
            AlertTile(context, d, GlanceModifier.defaultWeight())
            if (d.weather.isNotEmpty()) Spacer(GlanceModifier.width(8.dp))
        }
        if (d.weather.isNotEmpty()) {
            Row(
                modifier = GlanceModifier.defaultWeight().height(38.dp).background(WidgetColors.tile).cornerRadius(12.dp).padding(horizontal = 4.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                // One column per day: date on top, temperature below ("24/2" / "24–29°"), so narrow cells do not clip text.
                for (cell in d.weather) {
                    val date = cell.substringBefore(' ')
                    val temp = cell.substringAfter(' ', "")
                    Column(modifier = GlanceModifier.defaultWeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                        Text(date, maxLines = 1, style = style(10, WidgetColors.textMuted, align = TextAlign.Center))
                        Text(temp, maxLines = 1, style = style(11, WidgetColors.text, bold = true, align = TextAlign.Center))
                    }
                }
            }
        }
    }
    Spacer(GlanceModifier.defaultWeight())
    Row(modifier = GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        if (d.actions.isEmpty()) {
            Text(d.updated, maxLines = 1, style = style(11, WidgetColors.textMuted), modifier = GlanceModifier.defaultWeight())
            if (d.openLabel.isNotEmpty()) OpenPill(context, d.openLabel, d.open)
        } else {
            d.actions.forEachIndexed { i, (id, label) ->
                if (i > 0) Spacer(GlanceModifier.width(6.dp))
                ActionPill(id, label, primary = i == 0)
            }
        }
    }
}

/** 4×2 size: task, disease or reason, one button. */
@Composable
private fun ColumnScope.Medium(context: Context, d: WidgetData) {
    Header(d, listOf(d.title, d.progressText).filter { it.isNotEmpty() }.joinToString(" · "))
    Spacer(GlanceModifier.height(8.dp))
    TaskRow(context, d, iconSize = 40, textSp = 18, sub = if (d.alert.isNotEmpty()) d.alert else d.hint, subOpen = d.alertOpen.ifEmpty { null })
    Spacer(GlanceModifier.defaultWeight())
    Row(modifier = GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(d.updated, maxLines = 1, style = style(11, WidgetColors.textMuted), modifier = GlanceModifier.defaultWeight())
        val first = d.actions.firstOrNull()
        if (first != null) ActionPill(first.first, first.second, primary = true)
        else if (d.openLabel.isNotEmpty()) OpenPill(context, d.openLabel, d.open)
    }
}

/** 2×2 size: season progress ring, task, level chip. */
@Composable
private fun ColumnScope.Small(context: Context, d: WidgetData) {
    Column(modifier = GlanceModifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) {
        Box(
            modifier = GlanceModifier.size(64.dp).clickable(actionStartActivity<MainActivity>(context, openUri("tien_do"))),
            contentAlignment = Alignment.Center,
        ) {
            Image(provider = ImageProvider(ringBitmap(context, d.progress)), contentDescription = d.progressText, modifier = GlanceModifier.size(64.dp))
            Text(d.dayShort, maxLines = 1, style = style(13, WidgetColors.text, bold = true, align = TextAlign.Center))
        }
        Spacer(GlanceModifier.height(4.dp))
        Text(d.task, maxLines = 2, style = style(14, WidgetColors.text, bold = true, align = TextAlign.Center))
        Spacer(GlanceModifier.defaultWeight())
        StatusChip(d.status, d.statusText)
    }
}

/** Widget header: season name (or crop · stage) on the left, level chip on the right. */
@Composable
private fun Header(d: WidgetData, left: String) {
    Row(modifier = GlanceModifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        Text(left, maxLines = 1, style = style(13, WidgetColors.textSecondary), modifier = GlanceModifier.defaultWeight())
        StatusChip(d.status, d.statusText)
    }
}

/** Main task row: round lime cell with an icon, large text; tap opens the task card. */
@Composable
private fun TaskRow(context: Context, d: WidgetData, iconSize: Int, textSp: Int, sub: String = d.hint, subOpen: String? = null) {
    Row(
        modifier = GlanceModifier.fillMaxWidth().clickable(actionStartActivity<MainActivity>(context, openUri(d.open))),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Box(
            modifier = GlanceModifier.size(iconSize.dp).background(WidgetColors.lime).cornerRadius((iconSize / 2).dp),
            contentAlignment = Alignment.Center,
        ) {
            Image(
                provider = ImageProvider(taskIconRes(d.taskIcon)),
                contentDescription = null,
                colorFilter = ColorFilter.tint(ColorProvider(WidgetColors.onLime)),
                modifier = GlanceModifier.size((iconSize * 0.55f).dp),
            )
        }
        Spacer(GlanceModifier.width(10.dp))
        Column(modifier = GlanceModifier.defaultWeight()) {
            Text(d.task, maxLines = 1, style = style(textSp, WidgetColors.text, bold = true))
            if (sub.isNotEmpty()) {
                val m = if (subOpen != null) GlanceModifier.clickable(actionStartActivity<MainActivity>(context, openUri(subOpen))) else GlanceModifier
                Text(sub, maxLines = 1, style = style(13, WidgetColors.textSecondary), modifier = m)
            }
        }
    }
}

/** Disease alert cell: small disease photo and text; tap opens the disease card. */
@Composable
private fun AlertTile(context: Context, d: WidgetData, modifier: GlanceModifier) {
    Row(
        modifier = modifier.height(38.dp)
            .background(if (d.alertUrgent) WidgetColors.actTile else WidgetColors.watchTile)
            .cornerRadius(12.dp)
            .padding(horizontal = 6.dp)
            .clickable(actionStartActivity<MainActivity>(context, openUri(d.alertOpen))),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        val image = assetBitmap(context, d.alertImage, 96)
        if (image != null) {
            Image(provider = ImageProvider(image), contentDescription = null, contentScale = ContentScale.Crop, modifier = GlanceModifier.size(26.dp).cornerRadius(6.dp))
            Spacer(GlanceModifier.width(6.dp))
        }
        Text(d.alert, maxLines = 2, style = style(12, WidgetColors.text))
    }
}

/** Lime button that opens a screen, e.g. "Xem 3 cách" at the decision milestone. */
@Composable
private fun OpenPill(context: Context, label: String, target: String) {
    Box(
        modifier = GlanceModifier
            .background(WidgetColors.lime)
            .cornerRadius(18.dp)
            .padding(horizontal = 14.dp, vertical = 7.dp)
            .clickable(actionStartActivity<MainActivity>(context, openUri(target))),
        contentAlignment = Alignment.Center,
    ) {
        Text(label, maxLines = 1, style = style(13, WidgetColors.onLime, bold = true))
    }
}

/** Option buttons: the first on lime, the rest on glass. */
@Composable
private fun ActionPill(id: String, label: String, primary: Boolean) {
    Box(
        modifier = GlanceModifier
            .background(if (primary) WidgetColors.lime else WidgetColors.pill)
            .cornerRadius(18.dp)
            .padding(horizontal = 12.dp, vertical = 6.dp)
            .clickable(actionRunCallback<ChooseAction>(actionParametersOf(ChooseAction.KEY to id))),
        contentAlignment = Alignment.Center,
    ) {
        Text(label, maxLines = 1, style = style(13, if (primary) WidgetColors.onLime else WidgetColors.text, bold = primary))
    }
}

@Composable
private fun Bar(progress: Int, heightDp: Int) {
    LinearProgressIndicator(
        progress = progress / 100f,
        modifier = GlanceModifier.fillMaxWidth().height(heightDp.dp),
        color = ColorProvider(WidgetColors.lime),
        backgroundColor = ColorProvider(WidgetColors.track),
    )
}

/** Level chip: solid color with text ("Cần để ý"); color never stands alone (§7.1). */
@Composable
private fun StatusChip(status: String, text: String) {
    if (text.isEmpty()) return
    val (bg, fg) = when (status) {
        "ok" -> WidgetColors.ok to WidgetColors.onLime
        "watch" -> WidgetColors.watch to WidgetColors.onLime
        "act" -> WidgetColors.act to Color.White
        else -> WidgetColors.pill to WidgetColors.text
    }
    Box(modifier = GlanceModifier.background(bg).cornerRadius(12.dp).padding(horizontal = 9.dp, vertical = 3.dp)) {
        Text(text, maxLines = 1, style = style(12, fg, bold = true))
    }
}

private fun taskIconRes(kind: String): Int = when (kind) {
    "nuoc" -> R.drawable.ic_w_nuoc
    "nuoc_ngot" -> R.drawable.ic_w_nuoc_ngot
    "moc" -> R.drawable.ic_w_moc
    else -> R.drawable.ic_w_viec
}

/** Season progress ring drawn as a bitmap (Glance has no percentage circle). */
private fun ringBitmap(context: Context, percent: Int): Bitmap {
    val px = (64 * context.resources.displayMetrics.density).toInt().coerceAtLeast(64)
    val bmp = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bmp)
    val stroke = px * 0.11f
    val r = RectF(stroke / 2, stroke / 2, px - stroke / 2, px - stroke / 2)
    val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = stroke; strokeCap = Paint.Cap.ROUND }
    paint.color = WidgetColors.track.toArgb()
    canvas.drawArc(r, 0f, 360f, false, paint)
    paint.color = WidgetColors.lime.toArgb()
    canvas.drawArc(r, -90f, 360f * percent.coerceIn(0, 100) / 100f, false, paint)
    return bmp
}

/** Image from the Flutter bundle (e.g. disease photo), scaled down to about [maxPx] per side. Null on error: the widget still draws, just without the image. */
private fun assetBitmap(context: Context, path: String, maxPx: Int): Bitmap? {
    if (path.isEmpty()) return null
    return try {
        val name = "flutter_assets/$path"
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.assets.open(name).use { BitmapFactory.decodeStream(it, null, bounds) }
        var sample = 1
        while (bounds.outWidth / (sample * 2) >= maxPx && bounds.outHeight / (sample * 2) >= maxPx) sample *= 2
        context.assets.open(name).use { BitmapFactory.decodeStream(it, null, BitmapFactory.Options().apply { inSampleSize = sample }) }
    } catch (e: Exception) {
        null
    }
}

private fun style(sizeSp: Int, color: Color, bold: Boolean = false, align: TextAlign = TextAlign.Start) = TextStyle(
    color = ColorProvider(color),
    fontSize = sizeSp.sp,
    fontWeight = if (bold) FontWeight.Bold else FontWeight.Normal,
    textAlign = align,
)

/** Widget option button: hands off to background Dart (lib/platform/widget_actions.dart) without opening the app. */
class ChooseAction : ActionCallback {
    override suspend fun onAction(context: Context, glanceId: GlanceId, parameters: ActionParameters) {
        val id = parameters[KEY] ?: return
        HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("trolymuavu://chon?id=" + Uri.encode(id))).send()
    }

    companion object {
        val KEY = ActionParameters.Key<String>("action_id")
    }
}
