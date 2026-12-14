#import "tags.typ": article-tags, prepare-page-tags, tag-navigation
#import "math.typ": template-math
#import "refs.typ": template-refs
#import "notes.typ": template-notes
#import "figures.typ": template-figures
#import "blog-entry.typ": blog-entry
#import "layout.typ": full-width, margin-note, template-quotes
#import "text-style.typ": template-text-style
#import "links.typ": icon-link, template-links
#import "metadata.typ": metadata
#import "byline.typ": template-byline
#import "theorems.typ": theorem, corollary, remark, definition, lemma, proposition, problem, proof, reset-theorems

/// The main wrapper function of Tufted Blog Template.
///
/// Used to generate a complete HTML page structure,
/// including SEO metadata, CSS/JS resource loading, and header and footer layout.
#let tufted-web(
  header-links: (:),
  header-icons: (),
  tags: (),
  tag-index: none,
  favicon: "/assets/favicon.ico",

  // Meta data
  title: "",
  author: none,
  description: "",
  lang: "zh",
  date: none,
  extra-info: none,
  website-title: "",
  website-url: none,

  // For SEO
  image-path: none,

  // For RSS
  feed-dir: (),

  // Custom header and footer
  header-elements: (),
  footer-elements: (),

  fonts: (:),

  // Custom CSS and JS Scripts
  css: ("/assets/custom.css",),
  js-scripts: (),

  // Show complete author-date bibliography entries beside their first citation.
  margin-citations: false,

  content,
) = {
  // Apply styling
  show: template-text-style
  show: template-math
  show: template-refs
  show: template-notes
  show: template-figures
  show: template-quotes
  show: template-links
  show line: it => if target() == "html" { html.hr() } else { it }

  set text(lang: lang.split("-").first())
  set raw(syntaxes: (
    "custom-syntaxes/Just.sublime-syntax",
    "custom-syntaxes/Mermaid.sublime-syntax",
    "custom-syntaxes/JSON5.sublime-syntax",
    "custom-syntaxes/JSONC.sublime-syntax",
  ))

  // Prepare tags for a page.
  let (tags, groups, active, title, description, date, extra-info, content) = prepare-page-tags(
    tags,
    tag-index,
    (title: title, description: description, date: date, extra-info: extra-info, content: content),
    lang: lang,
  )
  show: template-byline.with(author: author, date: date, extra-info: extra-info, tags-content: if tags.len() > 0 {
    article-tags(tags)
  } else { [] })

  html.html(
    lang: lang,
    {
      // Head
      html.head({
        if active == none {
          if tags.len() > 0 { html.meta(name: "article-tags", content: json.encode(tags)) }
          if tag-index != none { html.meta(name: "tag-index", content: tag-index) }
        }
        // All metadata
        metadata(
          title: title,
          author: author,
          description: description,
          lang: lang,
          date: date,
          website-title: website-title,
          website-url: website-url,
          favicon: favicon,
          image-path: image-path,
          feed-dir: feed-dir,
        )

        // load CSS
        let base-css = (
          "https://cdnjs.cloudflare.com/ajax/libs/tufte-css/1.8.0/tufte.min.css",
          "/assets/tufted.css",
          "/assets/theme.css",
        )
        let as-array(paths) = if type(paths) == str { (paths,) } else { paths }
        for (css-link) in (base-css + as-array(css)).dedup() {
          html.link(rel: "stylesheet", href: css-link)
        }

        // Load web fonts: font files get @font-face rules, other URLs are stylesheets
        assert(type(fonts) == dictionary, message: "fonts must map font family names to URLs")
        let font-formats = (woff2: "woff2", woff: "woff", ttf: "truetype", otf: "opentype")
        let font-faces = ()
        let font-css = ()
        for (family, src) in fonts {
          assert(type(src) == str, message: "fonts must map font family names to URLs")
          assert(
            not family.contains("\"") and not src.contains("\""),
            message: "Font family names and URLs must not contain double quotes",
          )

          let extension = lower(src.split("?").first().split("#").first().split(".").last())
          if extension in font-formats {
            font-faces.push(
              "@font-face { font-family: \""
                + family
                + "\"; src: url(\""
                + src
                + "\") format(\""
                + font-formats.at(extension)
                + "\"); font-display: swap; }",
            )
          } else {
            font-css.push(src)
          }
        }
        for (css-link) in font-css.dedup() {
          html.link(rel: "stylesheet", href: css-link)
        }
        if font-faces.len() > 0 {
          html.style(font-faces.join("\n"))
        }

        // load JS scripts
        let base-js = (
          "/assets/scripts/code-blocks.js",
          "/assets/scripts/format-headings.js",
          "/assets/scripts/theme-toggle.js",
          "/assets/scripts/marginnote-toggle.js",
          "/assets/scripts/toc.js",
          "/assets/scripts/back-to-top.js",
          "/assets/scripts/math-copy.js",
        )
        for (js-src) in (base-js + as-array(js-scripts)).dedup() {
          if js-src == "/assets/scripts/theme-toggle.js" {
            html.script(src: js-src)
          } else {
            html.script(src: js-src, defer: true)
          }
        }
        // Insert citation notes before the layout module collects them.
        if margin-citations {
          html.script(type: "module", src: "/assets/scripts/cite-margin.js")
        }
        html.script(type: "module", src: "/assets/scripts/sidenote-layout.js")
      })

      // Body
      html.body({
        // Site header with brand, navigation, search, and theme controls.
        html.div(
          class: "site-header-shell",
          html.header(
            class: "site-header site-header-nav",
            {
              html.div(
                class: "site-header-brand",
                {
                  for (i, element) in header-elements.enumerate() {
                    element
                    if i < header-elements.len() - 1 {
                      html.br()
                    }
                  }
                }
              )

              if header-links != none {
                html.nav(
                  class: "site-nav",
                  {
                    for (href, title) in header-links {
                      html.a(href: href, title)
                    }
                    html.div(class: "site-nav-actions", {
                      html.elem(
                        "div",
                        attrs: (class: "site-search", role: "search"),
                        {
                          html.elem(
                            "input",
                            attrs: (
                              type: "search",
                              class: "site-search-input",
                              placeholder: "搜索文章…",
                              aria-label: "搜索站点",
                              autocomplete: "off",
                            ),
                          )
                          html.elem(
                            "div",
                            attrs: (
                              class: "site-search-results",
                              role: "listbox",
                            ),
                            "",
                          )
                        },
                      )
                      // Custom header icons
                      for icon in header-icons {
                        icon
                      }
                      // RSS feed icon
                      if feed-dir != none and feed-dir.len() > 0 {
                        let label = if lang.starts-with("zh") { "订阅 RSS" } else { "Subscribe via RSS" }
                        html.elem(
                          "a",
                          attrs: (
                            href: "/feed.xml",
                            class: "nav-icon rss-link",
                            type: "application/rss+xml",
                            aria-label: label,
                            title: label,
                          ),
                          "",
                        )
                      }
                      // Toggle theme button
                      html.elem(
                        "button",
                        attrs: (
                          id: "theme-toggle",
                          class: "theme-toggle-btn",
                          type: "button",
                          aria-label: "Toggle theme",
                        ),
                        "",
                      )
                    })
                  },
                )
              }
            }
          )
        )

        // Main content
        html.article(
          html.section({
            tag-navigation(groups, lang: lang, active: active)
            content
          }),
        )

        // Custom footer elements
        html.footer({
          for (i, element) in footer-elements.enumerate() {
            element
            if i < footer-elements.len() - 1 {
              html.br()
            }
          }
        })
      })
    },
  )
}
