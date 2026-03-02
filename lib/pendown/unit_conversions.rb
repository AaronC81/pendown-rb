module PenDown
  # Mixin for unit conversions
  module UnitConversions
    def mpt_to_pt(mpt) = mpt / 1000
    def mpt_to_mm(mpt) = mpt_to_pt(mpt) * 0.354
  end
end
