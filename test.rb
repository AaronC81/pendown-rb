require_relative 'lib/pendown/bytes'
require_relative 'lib/pendown/document'
require_relative 'lib/pendown/diagnostics'
require_relative 'lib/pendown/typst'

bytes = PenDown::Bytes.new(File.binread(File.join(__dir__, 'reference', 'docs', "#{ARGV[0]},d40")))
diag = PenDown::Diagnostics::Console.new

doc = PenDown::Document.from_bytes(bytes, diag)
pp doc

typst = PenDown::TypstDocument.new
typst.convert_from(doc, diag)
File.write(File.join(__dir__, 'out.typ'), typst.output.to_s)
