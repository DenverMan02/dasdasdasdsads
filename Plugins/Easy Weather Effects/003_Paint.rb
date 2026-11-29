#===============================================================================
# Drawing helpers used to build weather particle bitmaps.
#===============================================================================
module CustomWeather
  module Paint
    module_function

    # Copy of color with its alpha multiplied by mult.
    def fade(color, mult)
      return Color.new(color.red, color.green, color.blue, (color.alpha * mult).to_i)
    end

    # Filled circle of radius r centred on (cx, cy), clipped horizontally.
    def disc(bm, cx, cy, r, color)
      return if r < 0
      (-r..r).each do |dy|
        half = Math.sqrt([(r * r) - (dy * dy), 0].max).floor
        x0 = [cx - half, 0].max
        w  = [cx + half, bm.width - 1].min - x0 + 1
        bm.fill_rect(x0, cy + dy, w, 1, color) if w > 0
      end
    end

    # Filled ellipse centred on (cx, cy), clipped to the bitmap.
    def ellipse(bm, cx, cy, rx, ry, color)
      return if rx <= 0 || ry <= 0
      (-ry..ry).each do |dy|
        y = cy + dy
        next if y < 0 || y >= bm.height
        frac = 1.0 - ((dy.to_f / ry)**2)
        next if frac <= 0
        half = (rx * Math.sqrt(frac)).floor
        x0 = [cx - half, 0].max
        w  = [cx + half, bm.width - 1].min - x0 + 1
        bm.fill_rect(x0, y, w, 1, color) if w > 0
      end
    end

    # Plus sign: a thick x thick centre at (x, y) with arms of length arm.
    def cross(bm, x, y, arm, color, thick = 1)
      bm.fill_rect(x, y - arm, thick, (arm * 2) + thick, color)
      bm.fill_rect(x - arm, y, (arm * 2) + thick, thick, color)
    end

    # Bitmap from rows of palette characters: "0"-"9", "a"-"z", "A"-"Z" index
    # into palette, "." is transparent.
    PIXEL_CHARS = (("0".."9").to_a + ("a".."z").to_a + ("A".."Z").to_a).join

    def pixel_art(rows, palette)
      bm = Bitmap.new(rows.map(&:length).max, rows.length)
      rows.each_with_index do |row, y|
        x = 0
        while x < row.length
          char = row[x]
          run = 1
          run += 1 while row[x + run] == char
          bm.fill_rect(x, y, run, 1, palette[PIXEL_CHARS.index(char)]) if char != "."
          x += run
        end
      end
      return bm
    end

    # Horizontal line whose ends fade out over fade_w pixels.
    def tapered_line(w, h, color, fade_w)
      bm = Bitmap.new(w, h)
      bm.fill_rect(fade_w, 0, w - (fade_w * 2), h, color)
      fade_w.times do |i|
        c = Color.new(color.red, color.green, color.blue, ((i.to_f / fade_w) * color.alpha).round)
        bm.fill_rect(i, 0, 1, h, c)
        bm.fill_rect(w - 1 - i, 0, 1, h, c)
      end
      return bm
    end
  end
end
