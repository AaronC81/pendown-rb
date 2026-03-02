require_relative 'lib/pendown/bytes'
require_relative 'lib/pendown/document'
require_relative 'lib/pendown/diagnostics'

bytes = PenDown::Bytes.new(File.binread(File.join(__dir__, 'reference', 'docs', "#{ARGV[0]},d40")))
diag = PenDown::Diagnostics::Console.new

doc = PenDown::Document.from_bytes(bytes, diag)
pp doc
