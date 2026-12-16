# Accessibility

This file summarises the accessibility status of the documentation platform. It links to the three statements of the project. It does not replace them.

## Statements

The project runs three websites. Each website has its own statement in German. Each statement covers only its own website.

| Website                | Statement                                                                                            |
| ---------------------- | ---------------------------------------------------------------------------------------------------- |
| Portal                 | <https://stadtgeschichtebasel.ch/barrierefreiheitserklaerung>                                        |
| Research platform      | <https://forschung.stadtgeschichtebasel.ch/barrierefreiheitserklaerung.html>                         |
| Documentation platform | <https://dokumentation.stadtgeschichtebasel.ch/products/interna/barrierefreiheit/> (this repository) |

The statement of the documentation platform is `products/interna/barrierefreiheit/index.qmd`. It is the reference for this website. It also lists the open barriers.

## Target

- The target is WCAG 2.2, level AA.
- The website was built with WCAG 2.1 in mind.
- The project makes no claim of conformance.

## Test of this platform

- Date: 16 December 2026.
- Test object: a local build of the working state of pull request 122. The build used jampack 0.35.0, as the deployment does. This was not the published website.
- Tools: axe-core 4.14.1, Google Chrome 156.0.8078.4, Playwright 1.64.1 and Quarto 1.11.9.
- Automatic test: all 196 HTML pages, at 1280 px and 320 CSS px width.
- In-depth test: 12 pages. The test opened the search overlay. At 320 CSS px, it also opened the navigation menu and the sidebar.
- Manual test: the first 14 focus stops of each page, the skip link, the search and the sidebar toggle by keyboard, landmarks and headings of the statement, horizontal scrolling at 320 CSS px, and 200 % zoom on the statement.
- Not tested: screen readers, touch operation, browsers other than Chrome, PDF files, third-party embeds, and the quality of text and image descriptions.
- Before the changes, the same method found these problems on the published website: a logo link without a name, small targets in the sidebar, low contrast, and horizontal scrolling at 320 CSS px. The tested build has none of them.
- Automatic tools find only part of all problems. The test is not proof of conformance.
- Earlier WCAG 2.1 evaluations of the portal and the research platform are on the documentation platform. See [portal](https://dokumentation.stadtgeschichtebasel.ch/products/coding/portal/#barrierefreiheit) and [research platform](https://dokumentation.stadtgeschichtebasel.ch/products/coding/plattform/#barrierefreiheit). They are historical. They do not prove WCAG 2.2 conformance.

## Open barriers of this platform

All open barriers come from Quarto components. The statement gives impact and alternatives.

- The search overlay has nested interactive elements (axe rule `nested-interactive`).
- Collapsible callout boxes (55 boxes on 43 pages) do not open with the keyboard. They also use `aria-expanded` on an element that does not allow it.
- The sidebar toggle at narrow widths uses `aria-expanded` on elements that do not allow it.
- The citation block at the end of a page has no list around its list item (axe rule `aria-required-parent`, 182 of 196 pages).
- PDF files, slides, posters, third-party material and embedded YouTube and Spotify content were not optimised or tested. The HTML chapters under `volumes/` are the alternative to the PDF files.

## Status after 31 December 2026

- The official end date of the project is 31 December 2026.
- After that date, nobody maintains or develops the websites.
- The project gives no promise of training, regular checks or improvements.
- Reports of accessibility problems will not lead to fixes.

## Contact

- Write to <info@stadtgeschichtebasel.ch>.
- The address is expected to stay reachable until the end of 2031.
- The project does not promise a reply.
