require 'stringio'

module PenDown
  class TypstDocument
    def initialize(page_numbers: false, extra_footer: nil)
      @page_numbers = page_numbers
      @extra_footer = extra_footer
      @output = StringIO.new
    end

    def convert_from(doc, diag)
      # Because the margins can change line-to-line, the page has no horizontal margin and instead
      # puts each piece of content in a box with its own margin.
      outn "#set page("
      outn "  width: #{doc.page_width_mm}mm,"
      outn "  height: #{doc.page_height_mm}mm,"
      # TODO: don't currently parse vertical ruler so don't know how to set this
      outn "  margin: (left: 0mm, right: 0mm, top: 20mm, bottom: 20mm),"
      outn ")"
      if @page_numbers || @extra_footer
        outn "#set page(footer: context [ #pad(x: 15mm)[ "
        if @extra_footer
          outn @extra_footer
        end
        outn "  #h(1fr)"
        if @page_numbers
          outn '  Page  #counter(page).display("1 of 1", both: true)'
        end
        outn "]])"
      end

      # TODO: bit of a guess, seems about right
      outn "#set par(spacing: 2mm, leading: 2mm)"

      doc.paragraphs.each do |paragraph|
        # TODO: colour
        # TODO: leading space

        horizontal_ruler = doc.horizontal_ruler_directory.ruler_by_id(paragraph.horizontal_ruler_id)

        outn "#pad("
        outn "  left: #{horizontal_ruler.left_mm}mm,"
        outn "  right: #{doc.page_width_mm - horizontal_ruler.right_mm}mm,"
        outn ")["

        # Tracking adjustment to make Typst's font match Trinity more closely, avoiding 
        # unintentional line breaks
        font = doc.font_directory.font_by_id(paragraph.font_id)
        outn "#set text(size: #{font.size_pt}pt, tracking: -0.15pt)"

        if font.height_pt != font.size_pt
          diag.warn "Typst does not support fonts with mismatched size and height"
        end

        case paragraph.justification
        when :left
          outn "#align(left)["
        when :right
          outn "#align(right)["
        when :left_right
          outn "#par(justify: true)["
        when :centre
          outn "#align(center)["
        end

        paragraph.content_stream.each do |c|
          case c
          when ContentStream::Text
            # TODO: escape
            
            # Multiple spaces, especially leading at the start of line, should be preserved in case
            # documents use them for layout - so swap them for non-breaking spaces
            out c.content.gsub(' ', '~')
          when ContentStream::LineWrap
            outn "\\"
          when ContentStream::LineBreak
            # The non-breaking space (~) works around some bizarre layout problem where Typst leaves
            # a much larger gap than it needs to
            outn "~ \\"
          when ContentStream::UnderlineBegin
            out "#underline["
          when ContentStream::UnderlineEnd
            out "]"
          else
            raise 'unsupported content stream'
          end
        end
        outn "]]"
        outn
      end
    end

    def output
      @output.string
    end

    private def out(x) = @output.print(x)
    private def outn(x = "") = @output.puts(x)
  end
end
