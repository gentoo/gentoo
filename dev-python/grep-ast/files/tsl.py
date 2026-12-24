from tree_sitter import Language, Parser
import tree_sitter_bash
import tree_sitter_c
import tree_sitter_cmake
import tree_sitter_cpp
import tree_sitter_css
import tree_sitter_c_sharp
import tree_sitter_gleam
import tree_sitter_go
import tree_sitter_html
import tree_sitter_haskell
import tree_sitter_java
import tree_sitter_javascript
import tree_sitter_lua
import tree_sitter_markdown
import tree_sitter_ocaml
import tree_sitter_php
import tree_sitter_python
import tree_sitter_racket
import tree_sitter_ruby
import tree_sitter_rust
import tree_sitter_scala
import tree_sitter_typescript
import tree_sitter_xml

USING_TSL_PACK = True

LANGUAGE_MAPPING = {
        "bash": tree_sitter_bash.language(),
        "c": tree_sitter_c.language(),
        "cmake": tree_sitter_cmake.language(),
        "cpp": tree_sitter_cpp.language(),
        "csharp": tree_sitter_c_sharp.language(),
        "css": tree_sitter_css.language(),
        "dtd": tree_sitter_xml.language_dtd(),
        "gleam": tree_sitter_gleam.language(),
        "go": tree_sitter_go.language(),
        "haskell": tree_sitter_haskell.language(),
        "html": tree_sitter_html.language(),
        "java": tree_sitter_java.language(),
        "javascript": tree_sitter_javascript.language(),
        "lua": tree_sitter_lua.language(),
        "markdown": tree_sitter_markdown.language(),
        "markdown_inline": tree_sitter_markdown.inline_language(),
        "ocaml": tree_sitter_ocaml.language_ocaml(),
        "ocaml_interface": tree_sitter_ocaml.language_ocaml_interface(),
        "php": tree_sitter_php.language_php(),
        "python": tree_sitter_python.language(),
        "racket": tree_sitter_racket.language(),
        "ruby": tree_sitter_ruby.language(),
        "rust": tree_sitter_rust.language(),
        "scala": tree_sitter_scala.language(),
        "tsx": tree_sitter_typescript.language_tsx(),
        "typescript": tree_sitter_typescript.language_typescript(),
        "xml": tree_sitter_xml.language_xml(),
}

def get_language(lang: str):
    if lang in LANGUAGE_MAPPING:
        return Language(LANGUAGE_MAPPING[lang])
    raise ValueError(f"Unsupported language: {lang}")

def get_parser(lang: str):
    lang_obj = get_language(lang)
    parser = Parser(lang_obj)
    return parser

__all__ = [get_parser, get_language, USING_TSL_PACK]
