module PenDown
  # Descriptions of inline formatting or layout which can be applied to text.
  module ContentStream
    class Base
    end

    class Text < Base
      def initialize(content)
        @content = content
      end

      attr_accessor :content
    end

    class LineWrap < Base
    end

    class LineBreak < Base
    end

    class UnderlineBegin < Base
    end

    class UnderlineEnd < Base
    end

    def self.from_content(content, diag)
      items = []
      chars = content.chars
      underlining = false
      until chars.empty?
        char = chars.shift
        case char
        when "\n"
          items << LineBreak.new
        when "\r"
          items << LineWrap.new
        when "\x19".b
          if chars[0] == "\xC0".b && chars[1] == "\x10".b
            items << UnderlineBegin.new
            chars.shift
            chars.shift
            underlining = true
          elsif chars[0] == "\x00".b && chars[1] == "\x00".b
            items << UnderlineEnd.new
            chars.shift
            chars.shift
            underlining = false
          else
            diag.warn "Unrecognised underline sequence: #{chars[0].inspect}, #{chars[1].inspect}"
          end
        # TODO: script

        when "\t"
          diag.warn "Tab stops are not currently supported"

        else
          if items.last&.is_a?(Text)
            items.last.content += char
          else
            items << Text.new(char)
          end
        end
      end

      if underlining
        items << UnderlineEnd.new
      end

      # Now we've plucked out any important bytes, re-encode as UTF-8.
      items.each do |item|
        if item.is_a?(Text)
          item.content = item.content.force_encoding("Windows-1252").encode("UTF-8")
        end
      end

      items
    end
  end
end
