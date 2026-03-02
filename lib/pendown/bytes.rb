module PenDown
  # Mixin providing common methods for reading bytes.
  # 
  # Target class must provide:
  #   - `#owned_bytes`, returning `Bytes`
  #   - `#address`, the byte offset of the current slice
  #   - `#size`, the byte size of the current slice
  module ByteReader
    def slice(offset, size) = ByteSlice.new(owned_bytes, address + offset, size)
    def slice_rest(offset) = ByteSlice.new(owned_bytes, address + offset, owned_bytes.data.length - (address + offset))

    def read_bytes(offset, read_size)
      raise ArgumentError, "offset cannot be negative (got #{offset})" if offset < 0
      raise ArgumentError, "size cannot be negative (got #{read_size})" if read_size < 0

      if read_size == 0
        return ""
      end

      if offset + read_size - 1 >= size
        raise ArgumentError, "read out of range (from #{offset} for #{read_size} bytes; slice is #{read_size})"
      end

      owned_bytes.data.byteslice(address + offset, read_size)
    end

    def read_char(offset) = read_bytes(offset, 1)[0]
    def read_byte(offset) = read_bytes(offset, 1).unpack("C")[0]
    alias read_u8 read_byte

    def read_u16(offset) = read_bytes(offset, 2).unpack("S<")[0]
    def read_u32(offset) = read_bytes(offset, 4).unpack("L<")[0]

    # Already returns a string, but this makes the intent more clear
    def read_string(offset, read_size) = read_bytes(offset, read_size)

    def read_terminated_string(offset, terminator)
      buffer = ""

      loop do
        char = read_char(offset)
        if char == terminator
          return buffer
        end
        buffer += char
        offset += 1
      end
    end
  end

  # Owns a sequence of bytes, which can be sliced with a `ByteSlice`.
  class Bytes
    def initialize(data)
      @data = data
    end

    # Ruby byte string of underlying data
    attr_reader :data

    # Required for mixin
    def owned_bytes = self
    def address = 0
    def size = data.length
    
    include ByteReader
  end

  # Provides a window into a sequence of bytes owned by `Bytes`.
  class ByteSlice
    def initialize(owned_bytes, address, size)
      @owned_bytes = owned_bytes
      @address = address
      @size = size
    end

    attr_reader :owned_bytes, :address, :size
    
    include ByteReader
  end
end
