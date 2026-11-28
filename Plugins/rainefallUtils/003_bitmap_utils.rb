class Bitmap
  # INEFFICIENT, NOT RECOMMENDED FOR REALTIME USE
  def blur_rf(power, opacity = 128)
    power.times do |i|
      blur_fast(i, opacity / (i+1))
    end
  end
  
  # SLIGHTLY LESS INEFICCIENT
  def blur_fast(power, opacity = 128)
    blt(power * 2, 0, self, self.rect, opacity )
    blt(-power * 2, 0, self, self.rect, opacity)
    blt(0, power * 2, self, self.rect, opacity)
    blt(0, -power * 2, self, self.rect, opacity)
  end
end