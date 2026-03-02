require_relative 'diagnostics'
require_relative 'content_stream'

module PenDown
  Paragraph = Data.define(:content, :content_stream, :page_number, :font_id, :horizontal_ruler_id, :colour_id, :justification, :leading_space_mpt, :line_count, :font_height_mpt) do
    extend Diagnostics::Emitter

    def self.from_bytes(bytes, diag)
      # XX XX XX XX LL LL LL LL PP PP PP PP HH HH HH HH RR RR RR RR II KK CC 00 JJ 00 00 00
      content_length = bytes.read_u32(0)
      line_count = bytes.read_u32(4)
      leading_space_mpt = bytes.read_u32(8)
      font_height_mpt = bytes.read_u32(12)
      horizontal_ruler_id = bytes.read_u32(16)
      font_id = bytes.read_u8(20)
      colour_id = bytes.read_u8(21)
      page_number = bytes.read_u16(22)

      justification_raw = bytes.read_u8(24)
      justification =
        case justification_raw
        when 0
          :left
        when 1
          :left_right
        when 2
          :right
        when 4
          :centre
        else
          diag.warn "Unrecognised justification value (#{justification_raw})"
          :left
        end
      expect(diag, "justification trailer", "\0\0\0", bytes.read_bytes(25, 3))

      content = bytes.read_string(28, content_length)
      content_stream = ContentStream.from_content(content, diag)
      new(content, content_stream, page_number, font_id, horizontal_ruler_id, colour_id, justification, leading_space_mpt, line_count, font_height_mpt)
    end

    # Fixed-size header
    def byte_size = 28 + content.length
  end
end