module PenDown
  class FontDirectory
    def initialize(fonts, byte_size)
      @fonts = fonts
      @byte_size = byte_size
    end

    def self.from_bytes(bytes, diag)
      font_count = bytes.read_byte(0)

      fonts = []
      offset = 1 # skip count
      font_count.times do
        id = bytes.read_byte(offset)
        offset += 1

        name = bytes.read_terminated_string(offset, "\r")
        offset += name.length + 1

        size_raw = bytes.read_u32(offset)
        offset += 4
        height_raw = bytes.read_u32(offset)
        offset += 4

        fonts << Font.new(id, name, size_raw, height_raw)
      end

      new(fonts, offset)
    end

    attr_reader :fonts, :byte_size

    def font_by_id(id)
      fonts.find { it.id == id } or (raise ArgumentError, "no font with ID #{id}")
    end
  end

  class Font
    def initialize(id, name, size_raw, height_raw)
      @id = id
      @name = name
      @size_raw = size_raw
      @height_raw = height_raw
    end

    attr_reader :id, :name, :size_raw, :height_raw, :size_pt, :height_pt

    def size_pt = size_raw / 16
    def height_pt = height_raw / 16
  end
end
