module PenDown
  module Diagnostics
    # Base class for diagnostics (currently just warnings) emitted during document reading.
    class Base
      def warn(message)
        raise 'abstract'
      end
    end

    # Emit diagnostics to the console.
    class Console < Base
      def warn(message)
        puts "Warning: #{message}"
      end
    end

    # Mixin for common diagnostic utilities for diagnostic emitters.
    module Emitter
      def expect(diag, desc, expected, actual)
        if expected != actual
          diag.warn("Unexpected value: #{desc}: #{expected.inspect} != #{actual.inspect}")
        end
      end
    end
  end
end
