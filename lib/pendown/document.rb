require_relative 'error'
require_relative 'unit_conversions'
require_relative 'diagnostics'
require_relative 'font'
require_relative 'horizontal_ruler'
require_relative 'paragraph'

module PenDown
  class Document
    include UnitConversions
    extend Diagnostics::Emitter

    def initialize(page_width_mpt, page_height_mpt, font_directory, horizontal_ruler_directory, paragraphs)
      @page_width_mpt = page_width_mpt
      @page_height_mpt = page_height_mpt
      @font_directory = font_directory
      @horizontal_ruler_directory = horizontal_ruler_directory
      @paragraphs = paragraphs
    end

    attr_reader :page_width_mpt, :page_height_mpt, :font_directory, :horizontal_ruler_directory, :paragraphs
    def page_width_mm = mpt_to_mm(page_width_mpt)
    def page_height_mm = mpt_to_mm(page_height_mpt)

    def self.from_bytes(bytes, diag)
      if bytes.read_string(0, 2) != 'PD'
        raise ReadError, 'missing PD magic bytes'
      end

      # Not sure what these do, be permissive just in case
      expect(diag, 'magic byte trailer', "\x04\x07", bytes.read_string(2, 2))

      page_width_mpt = bytes.read_u32(4)
      page_height_mpt = bytes.read_u32(8)

      # Only ever seen 16 zeroes here
      expect(diag, 'page dimensions trailer', "\0" * 16, bytes.read_string(0xC, 0x10))
      
      # Parse remaining chunks of document
      fonts = FontDirectory.from_bytes(bytes.slice_rest(0x1C), diag)
      horizontal_rulers = HorizontalRulerDirectory.from_bytes(bytes.slice_rest(0x1C + fonts.byte_size), diag)

      paragraphs = []
      paragraph_count = bytes.read_u32(0x1C + fonts.byte_size + horizontal_rulers.byte_size)
      paragraph_offset = 0x1C + fonts.byte_size + horizontal_rulers.byte_size + 4
      paragraph_count.times do
        paragraph = Paragraph.from_bytes(bytes.slice_rest(paragraph_offset), diag)
        paragraphs << paragraph
        paragraph_offset += paragraph.byte_size
      end

      new(page_width_mpt, page_height_mpt, fonts, horizontal_rulers, paragraphs)
    end
  end  
end
