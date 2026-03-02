Gem::Specification.new do |spec|
  spec.name          = "pendown"
  spec.version       = "1.0.0"
  spec.authors       = ["Aaron Christiansen"]
  spec.email         = ["aaronc20000@gmail.com"]

  spec.summary       = %q{Parser and PDF converter for the Acorn Archimedes' PenDown word processor}
  spec.homepage      = "https://github.com/AaronC81/pendown-rb"
  spec.license       = "MIT"

  spec.files         = Dir.chdir(File.expand_path('..', __FILE__)) do
    `git ls-files -z`.split("\x0")
  end
  spec.bindir        = "bin"
  spec.executables   = ["pendown2pdf"]
  spec.require_paths = ["lib"]
end
