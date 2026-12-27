package app.tibyan.tibyan

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.text.Layout
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.StaticLayout
import android.text.TextDirectionHeuristics
import android.text.TextPaint
import android.text.TextUtils
import android.text.style.MetricAffectingSpan
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.io.File

/**
 * The widgets in the app's interface look («شكل الواجهة»). The app draws
 * each widget's frame as a picture (lib/features/home_widgets/widget_art.dart)
 * and writes, beside it, a spec of slots: where the day's text goes, in
 * which face, size and colour. Here the day's text is drawn into the
 * picture, so the day rolls over without the app.
 *
 * Which look: the widget's own choice (WidgetConfigureActivity,
 * `wcfg_<id>` = `style|mode`), or the app's (`wl_app`) for «كما في التطبيق».
 * With no picture yet (the app not opened since the update), the widget
 * keeps its plain layout.
 */
object WidgetLooks {
  enum class Shape { small, medium, large }

  /** A widget ready to show: its views and what it was built for. */
  class Look(val views: RemoteViews, val shape: Shape)

  fun configKey(id: Int) = "wcfg_$id"

  /** `layli_night`: the look widget [id] shows. */
  fun variant(data: SharedPreferences, id: Int): String {
    val app = (data.getString("wl_app", null) ?: "handasi_light").split("_")
    val cfg = data.getString(configKey(id), null)?.split("|")
    val style = cfg?.getOrNull(0)?.takeIf { it != "app" } ?: app[0]
    val mode = cfg?.getOrNull(1)?.takeIf { it != "app" } ?: app.getOrElse(1) { "light" }
    return "${style}_$mode"
  }

  /**
   * The nearest shape drawn, by the widget's size now: the large one only
   * for the verse (`face`), when it is about 4×4.
   */
  fun shape(manager: AppWidgetManager, id: Int, face: String = ""): Shape {
    val o = manager.getAppWidgetOptions(id)
    val w = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
    val h = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
    if (w <= 0 || h <= 0 || w.toFloat() / h >= 1.5f) return Shape.medium
    if (face == "verse" && w >= 250 && h >= 220) return Shape.large
    return Shape.small
  }

  /**
   * The picture of [face] for widget [id] with [texts] drawn into its
   * slots (`bar`: the progress, 0 … 1, as text), in [layout]; null when the
   * app has not drawn it yet. [look]: the picture's own variant instead of
   * the widget's look (the prayer's scene).
   */
  fun build(
      context: Context,
      data: SharedPreferences,
      manager: AppWidgetManager,
      id: Int,
      face: String,
      texts: Map<String, String?>,
      look: String? = null,
      layout: (Shape) -> Int,
  ): Look? {
    val shape = shape(manager, id, face)
    val spec = spec(data, face, shape, look ?: variant(data, id)) ?: return null
    val o = manager.getAppWidgetOptions(id)
    val density = context.resources.displayMetrics.density
    // The widget at its largest, in either orientation.
    fun px(vararg keys: String) = (keys.maxOf { o.getInt(it, 0) } * density).toInt()
    val picture = draw(
        context,
        spec,
        texts,
        px(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH),
        px(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT),
    ) ?: return null
    // Whole and unstretched in a widget of another shape; the taps move
    // in with the picture.
    val wDp = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0).toFloat()
    val hDp = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0).toFloat()
    val margins = WidgetFit.margins(picture.width.toFloat() / picture.height, wDp, hDp)
    val bitmap = fit(picture, margins, ground(spec, picture), spec)
    val views = RemoteViews(context.packageName, layout(shape))
    views.setImageViewBitmap(R.id.wl_image, bitmap)
    val padX = (margins.first * wDp * density).toInt()
    val padY = (margins.second * hDp * density).toInt()
    views.setViewPadding(R.id.wl_taps, padX, padY, padX, padY)
    views.setInt(
        R.id.wl_root,
        "setLayoutDirection",
        if (spec.optBoolean("rtl", true)) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
    )
    return Look(views, shape)
  }

  /**
   * [slotId]'s colour and size (a share of the picture's height) in the
   * picture widget [id] shows; null when there is none. For what the system
   * draws over the picture (the prayer's countdown).
   */
  fun slotStyle(
      data: SharedPreferences,
      manager: AppWidgetManager,
      id: Int,
      face: String,
      slotId: String,
      look: String? = null,
  ): Pair<Int, Float>? {
    val spec = spec(data, face, shape(manager, id, face), look ?: variant(data, id)) ?: return null
    val slots = spec.optJSONArray("slots") ?: return null
    for (i in 0 until slots.length()) {
      val s = slots.getJSONObject(i)
      if (s.optString("id") == slotId) return color(s.optString("color")) to s.optDouble("size").toFloat()
    }
    return null
  }

  /** The look's ground: the spec's, or the picture's corner. */
  private fun ground(spec: JSONObject, picture: Bitmap): Int =
      spec.optString("ground").takeIf { it.isNotEmpty() }?.let { color(it) }
          ?: picture.getPixel(1, 1)

  /**
   * [picture] centred on [ground] with [margins] around it; with [extend],
   * its edge rows or columns drawn out over the margins instead (a sky goes
   * on up and its land down).
   */
  private fun fit(picture: Bitmap, margins: Pair<Float, Float>, ground: Int, spec: JSONObject): Bitmap {
    if (margins.first <= 0f && margins.second <= 0f) return picture
    val (w, h) = WidgetFit.canvas(picture.width, picture.height, margins)
    val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(out)
    canvas.drawColor(ground)
    val left = (w - picture.width) / 2f
    val top = (h - picture.height) / 2f
    tiles(canvas, picture, spec, left, top, w, h)
    if (spec.optBoolean("extend", false)) {
      val pw = picture.width
      val ph = picture.height
      val paint = Paint(Paint.FILTER_BITMAP_FLAG)
      fun edge(src: Rect, dst: RectF) = canvas.drawBitmap(picture, src, dst, paint)
      if (top > 0f) {
        edge(Rect(0, 0, pw, 1), RectF(left, 0f, left + pw, top + 1f))
        edge(Rect(0, ph - 1, pw, ph), RectF(left, top + ph - 1f, left + pw, h.toFloat()))
      }
      if (left > 0f) {
        edge(Rect(0, 0, 1, ph), RectF(0f, top, left + 1f, top + ph))
        edge(Rect(pw - 1, 0, pw, ph), RectF(left + pw - 1f, top, w.toFloat(), top + ph))
      }
    }
    canvas.drawBitmap(picture, left, top, null)
    picture.recycle()
    return out
  }

  /**
   * The Zellige lattice carried on into the margins of a widget of another
   * shape: each of the spec's `tiles` that meets an edge of the picture
   * goes on past it on its ground, with the same stars (zellige.dart) in
   * the same places, and its rules run on through the margins.
   */
  private fun tiles(canvas: Canvas, picture: Bitmap, spec: JSONObject, left: Float, top: Float, w: Int, h: Int) {
    val tiles = spec.optJSONArray("tiles") ?: return
    val pw = picture.width.toFloat()
    val ph = picture.height.toFloat()
    val cell = (spec.optDouble("cell") * ph).toFloat()
    val star = (spec.optDouble("star") * ph).toFloat()
    if (cell < 2f) return
    val fill = Paint()
    val line = Paint(Paint.ANTI_ALIAS_FLAG).apply {
      style = Paint.Style.STROKE
      strokeWidth = cell / 40f
    }
    fun starPath(cx: Float, cy: Float, r: Float): Path {
      val p = Path()
      for (i in 0 until 16) {
        val rr = if (i % 2 == 0) r else r * 0.765f
        val a = -Math.PI / 2 + i * Math.PI / 8
        val x = cx + (Math.cos(a) * rr).toFloat()
        val y = cy + (Math.sin(a) * rr).toFloat()
        if (i == 0) p.moveTo(x, y) else p.lineTo(x, y)
      }
      p.close()
      return p
    }
    for (i in 0 until tiles.length()) {
      val t = tiles.optJSONObject(i) ?: continue
      val box = t.optJSONArray("r") ?: continue
      val x0 = (box.optDouble(0) * pw).toFloat()
      val y0 = (box.optDouble(1) * ph).toFloat()
      val x1 = x0 + (box.optDouble(2) * pw).toFloat()
      val y1 = y0 + (box.optDouble(3) * ph).toFloat()
      val areas = mutableListOf<RectF>()
      if (top > 0f && y0 <= 1f) areas += RectF(left + x0, 0f, left + x1, top + 0.5f)
      if (top > 0f && y1 >= ph - 1f) areas += RectF(left + x0, top + ph - 0.5f, left + x1, h.toFloat())
      if (left > 0f && x0 <= 1f) areas += RectF(0f, top + y0, left + 0.5f, top + y1)
      if (left > 0f && x1 >= pw - 1f) areas += RectF(left + pw - 0.5f, top + y0, w.toFloat(), top + y1)
      if (areas.isEmpty()) continue
      fill.color = color(t.optString("bg"))
      line.color = color(t.optString("line"))
      // The lattice's own origin: the box's corner in the picture.
      val ox = left + x0
      val oy = top + y0
      for (a in areas) {
        canvas.save()
        canvas.clipRect(a)
        canvas.drawRect(a, fill)
        val i0 = Math.floor(((a.left - ox) / cell).toDouble()).toInt() - 1
        val i1 = Math.ceil(((a.right - ox) / cell).toDouble()).toInt() + 1
        val j0 = Math.floor(((a.top - oy) / cell).toDouble()).toInt() - 1
        val j1 = Math.ceil(((a.bottom - oy) / cell).toDouble()).toInt() + 1
        for (j in j0..j1) {
          for (k in i0..i1) {
            val x = ox + k * cell
            val y = oy + j * cell
            canvas.drawPath(starPath(x, y, star), line)
            canvas.drawPath(starPath(x + cell / 2, y + cell / 2, star), line)
          }
        }
        canvas.restore()
      }
      // The rules along the box run on through the margins.
      val rules = t.optJSONArray("rules") ?: continue
      for (r in 0 until rules.length()) {
        val rule = rules.optJSONObject(r) ?: continue
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
          color = color(rule.optString("c"))
          strokeWidth = (rule.optDouble("w") * ph).toFloat()
        }
        if (rule.optBoolean("v")) {
          val x = left + (rule.optDouble("at") * pw).toFloat()
          if (top > 0f) {
            canvas.drawLine(x, 0f, x, top + 0.5f, paint)
            canvas.drawLine(x, top + ph - 0.5f, x, h.toFloat(), paint)
          }
        } else {
          val y = top + (rule.optDouble("at") * ph).toFloat()
          if (left > 0f) {
            canvas.drawLine(0f, y, left + 0.5f, y, paint)
            canvas.drawLine(left + pw - 0.5f, y, w.toFloat(), y, paint)
          }
        }
      }
    }
  }

  /** The spec of the look asked for; else the same style's light or night. */
  private fun spec(data: SharedPreferences, face: String, shape: Shape, variant: String): JSONObject? {
    val style = variant.substringBefore("_")
    val night = variant.endsWith("night") || variant.endsWith("black")
    val tries = listOf(variant, if (night) "${style}_night" else "${style}_light", "handasi_light")
    for (v in tries) {
      val raw = data.getString("wl_${face}_${shape.name}_$v", null) ?: continue
      return try {
        JSONObject(raw)
      } catch (_: Exception) {
        null
      }
    }
    return null
  }

  private var ui: Typeface? = null
  private var quran: Typeface? = null

  private fun face(context: Context, quranFace: Boolean, weight: Int): Typeface {
    val base =
        if (quranFace) {
          quran ?: load(context, "flutter_assets/assets/fonts/kfgqpc/uthmanic_hafs_v20.ttf").also { quran = it }
        } else {
          ui ?: load(context, "flutter_assets/assets/fonts/ofl/changa/Changa[wght].ttf").also { ui = it }
        }
    if (quranFace || Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return base
    return Typeface.create(base, weight.coerceIn(1, 1000), false)
  }

  private fun load(context: Context, asset: String): Typeface =
      try {
        Typeface.createFromAsset(context.assets, asset)
      } catch (_: Exception) {
        Typeface.DEFAULT
      }

  /** [width] × [height]: the widget in pixels, 0 when not known. */
  private fun draw(
      context: Context,
      spec: JSONObject,
      texts: Map<String, String?>,
      width: Int,
      height: Int,
  ): Bitmap? {
    val file = spec.optString("file")
    // home_widget's saveFile: the app's support directory, `home_widget/`.
    val dir = File(context.filesDir, "home_widget")
    val path = File(dir, file).takeIf { it.exists() } ?: return null
    val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
    BitmapFactory.decodeFile(path.path, options)
    options.inSampleSize = WidgetFit.sample(options.outWidth, options.outHeight, width, height)
    options.inJustDecodeBounds = false
    // Drawn on as it is, with no second copy in memory.
    options.inMutable = true
    options.inPreferredConfig = Bitmap.Config.ARGB_8888
    val bitmap = BitmapFactory.decodeFile(path.path, options) ?: return null
    val canvas = Canvas(bitmap)
    val w = bitmap.width.toFloat()
    val h = bitmap.height.toFloat()
    val slots = spec.optJSONArray("slots") ?: return bitmap
    for (i in 0 until slots.length()) {
      val s = slots.getJSONObject(i)
      val id = s.optString("id")
      val text = texts[id]
      if (text.isNullOrEmpty()) continue
      val r = RectF(
          (s.optDouble("x") * w).toFloat(),
          (s.optDouble("y") * h).toFloat(),
          ((s.optDouble("x") + s.optDouble("w")) * w).toFloat(),
          ((s.optDouble("y") + s.optDouble("h")) * h).toFloat(),
      )
      if (id == "ring") {
        ring(canvas, r, text.toFloatOrNull() ?: 0f, color(s.optString("color")), color(s.optString("track")))
        continue
      }
      if (id == "bar") {
        bar(
            canvas,
            r,
            text.toFloatOrNull() ?: 0f,
            color(s.optString("color")),
            color(s.optString("track")),
            spec.optBoolean("rtl", true),
        )
        continue
      }
      val quranFace = s.optString("font") == "quran"
      text(
          canvas,
          r,
          bolded(text, face(context, quranFace, 700)),
          face(context, quranFace, s.optInt("weight", 400)),
          (s.optDouble("size") * h).toFloat(),
          (s.optDouble("min") * h).toFloat(),
          color(s.optString("color")),
          s.optString("align"),
          s.optInt("lines", 1),
          spec.optBoolean("rtl", true),
          s.optBoolean("shadow", false),
      )
    }
    return bitmap
  }

  private fun color(hex: String): Int =
      try {
        Color.parseColor(hex)
      } catch (_: Exception) {
        Color.WHITE
      }

  private fun bar(canvas: Canvas, r: RectF, value: Float, fill: Int, track: Int, rtl: Boolean) {
    val p = Paint(Paint.ANTI_ALIAS_FLAG)
    val radius = r.height() / 2
    p.color = track
    canvas.drawRoundRect(r, radius, radius, p)
    p.color = fill
    val v = value.coerceIn(0f, 1f)
    if (v <= 0f) return
    // The bar fills from the reading side.
    val done = r.width() * v
    val part = if (rtl) RectF(r.right - done, r.top, r.right, r.bottom) else RectF(r.left, r.top, r.left + done, r.bottom)
    canvas.drawRoundRect(part, radius, radius, p)
  }

  /** A progress ring in [r]: its track, then [value] (0 … 1) from the top. */
  private fun ring(canvas: Canvas, r: RectF, value: Float, fill: Int, track: Int) {
    val width = r.width() * 0.055f
    val box = RectF(r).apply { inset(width / 2, width / 2) }
    val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
      style = Paint.Style.STROKE
      strokeWidth = width
      strokeCap = Paint.Cap.ROUND
      color = track
    }
    canvas.drawOval(box, p)
    val v = value.coerceIn(0f, 1f)
    if (v <= 0f) return
    p.color = fill
    canvas.drawArc(box, -90f, 360f * v, false, p)
  }

  /** A typeface for part of a text: the bold names. */
  private class FaceSpan(private val face: Typeface) : MetricAffectingSpan() {
    override fun updateDrawState(tp: TextPaint) {
      tp.typeface = face
    }

    override fun updateMeasureState(tp: TextPaint) {
      tp.typeface = face
    }
  }

  /** [text] with its `**…**` parts in [bold] (the prayers after the next). */
  private fun bolded(text: String, bold: Typeface): CharSequence {
    if (!text.contains("**")) return text
    val out = SpannableStringBuilder()
    text.split("**").forEachIndexed { i, part ->
      val start = out.length
      out.append(part)
      if (i % 2 == 1 && part.isNotEmpty()) {
        out.setSpan(FaceSpan(bold), start, out.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
      }
    }
    return out
  }

  /**
   * [text] in [r], shrunk from [size] toward [min] until it fits; [align]
   * `start`, `center` or `end` (from the reading side); [shadow]: the home
   * card's soft shadow, for words over a sky.
   */
  private fun text(
      canvas: Canvas,
      r: RectF,
      text: CharSequence,
      face: Typeface,
      size: Float,
      min: Float,
      color: Int,
      align: String,
      lines: Int,
      rtl: Boolean,
      shadow: Boolean,
  ) {
    val paint = TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
      typeface = face
      this.color = color
    }
    val alignment =
        when (align) {
          "center" -> Layout.Alignment.ALIGN_CENTER
          "end" -> Layout.Alignment.ALIGN_OPPOSITE
          else -> Layout.Alignment.ALIGN_NORMAL
        }
    var s = size
    var layout: StaticLayout
    while (true) {
      paint.textSize = s
      if (shadow) paint.setShadowLayer(s * 0.25f, 0f, s * 0.06f, 0x59000000)
      layout = StaticLayout.Builder
          .obtain(text, 0, text.length, paint, r.width().toInt().coerceAtLeast(1))
          .setAlignment(alignment)
          .setTextDirection(if (rtl) TextDirectionHeuristics.RTL else TextDirectionHeuristics.LTR)
          .setLineSpacing(0f, 1.05f)
          .setIncludePad(false)
          .build()
      val fits = layout.height <= r.height() && layout.lineCount <= lines
      if (fits || s <= min) break
      s = (s * 0.92f).coerceAtLeast(min)
    }
    if (layout.lineCount > lines || layout.height > r.height()) {
      // At the least size and still too long: the last lines end in «…».
      layout = StaticLayout.Builder
          .obtain(text, 0, text.length, paint, r.width().toInt().coerceAtLeast(1))
          .setAlignment(alignment)
          .setTextDirection(if (rtl) TextDirectionHeuristics.RTL else TextDirectionHeuristics.LTR)
          .setIncludePad(false)
          .setEllipsize(TextUtils.TruncateAt.END)
          .setMaxLines(lines.coerceAtMost((r.height() / (paint.fontSpacing)).toInt().coerceAtLeast(1)))
          .build()
    }
    canvas.save()
    canvas.translate(r.left, r.top + ((r.height() - layout.height) / 2).coerceAtLeast(0f))
    canvas.clipRect(0f, -2f, r.width(), r.height() + 2f)
    layout.draw(canvas)
    canvas.restore()
  }
}
