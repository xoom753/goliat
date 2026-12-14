require "propshaft/compiler"
require "jsminc"
require "cssminify"

class JsMinifier < Propshaft::Compiler
  def compile(asset, input)
    return input if input.strip.empty? || asset.path.to_s.end_with?(".min.js")

    JSMinC.minify(input)
  end
end

class CssMinifier < Propshaft::Compiler
  def compile(asset, input)
    return input if input.strip.empty? || asset.path.to_s.end_with?(".min.css")

    CSSminify.compress(input)
  end
end
