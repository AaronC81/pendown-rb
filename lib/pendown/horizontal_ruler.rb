require_relative 'unit_conversions'

module PenDown
  class HorizontalRulerDirectory
    MAX_TAB_STOPS = 16

    def initialize(rulers, byte_size)
      @rulers = rulers
      @byte_size = byte_size
    end

    def self.from_bytes(bytes, diag)
      ruler_count = bytes.read_u32(0)

      rulers = []
      offset = 4 # skip count
      ruler_count.times do
        id = bytes.read_u32(offset)
        offset += 4
        left_mpt = bytes.read_u32(offset)
        offset += 4
        right_mpt = bytes.read_u32(offset)
        offset += 4

        tab_stops_mpt = MAX_TAB_STOPS
          .times
          .map { |i| bytes.read_u32(offset + i * 4) }
          .reject { it.zero? }
        offset += 4 * MAX_TAB_STOPS

        rulers << HorizontalRuler.new(id, left_mpt, right_mpt, tab_stops_mpt)
      end

      new(rulers, offset)
    end

    attr_reader :rulers, :byte_size

    def ruler_by_id(id)
      rulers.find { it.id == id } or (raise ArgumentError, "no ruler with ID #{id}")
    end
  end

  class HorizontalRuler
    include UnitConversions

    def initialize(id, left_mpt, right_mpt, tab_stops_mpt)
      @id = id
      @left_mpt = left_mpt
      @right_mpt = right_mpt
      @tab_stops_mpt = tab_stops_mpt
    end

    attr_reader :id, :left_mpt, :right_mpt, :tab_stops_mpt

    def left_mm = mpt_to_mm(left_mpt)
    def right_mm = mpt_to_mm(right_mpt)
    def tab_stops_mm = tab_stops_mpt.map { mpt_to_mm(it) }
  end
end
