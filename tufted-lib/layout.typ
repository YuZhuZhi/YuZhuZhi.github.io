// TODO: figures and figures with captions inside margin notes

#let margin-note(content) = context {
  if target() == "html" {
    html.elem(
      "span",
      attrs: (class: "sidenote-anchor", aria-hidden: "true"),
      "\u{2060}",
    )
    html.span(class: "marginnote sidenote-manual", role: "note", content)
  } else {
    block(
      width: 100%,
      fill: rgb("#f0f2f5"),
      stroke: rgb("#d0d8e0"),
      radius: 4pt,
      inset: 8pt,
      above: 0.6em,
      below: 0.8em,
      content,
    )
  }
}

// TODO: implement <figure class="fullwidth">
// possible requires introspection or `set html.figure(class: "fullwidth")` support

#let full-width(content) = context {
  if target() == "html" {
    html.div(class: "fullwidth", content)
  } else {
    block(width: 100%, content)
  }
}

/// Style block quotes for HTML, with an optional trailing attribution.
///
/// - `content`: Document content containing quotes.
///
/// HTML quotes are block-level by default. Automatic quotation marks are omitted
/// for blocks; `quotes: true` adds language-aware marks around the body only.
/// Explicit inline quotes and paged output retain native rendering.
#let template-quotes(content) = {
  show quote.where(block: true): it => if target() == "html" {
    html.elem("blockquote", attrs: (class: "quote-block"), {
      html.div(class: "quote-body", {
        if it.quotes == true {
          quote(block: false, quotes: true, it.body)
        } else {
          it.body
        }
      })
      if it.attribution != none {
        html.div(class: "quote-attribution", it.attribution)
      }
    })
  } else {
    it
  }
  context {
    if target() == "html" {
      set quote(block: true)
      content
    } else {
      content
    }
  }
}
