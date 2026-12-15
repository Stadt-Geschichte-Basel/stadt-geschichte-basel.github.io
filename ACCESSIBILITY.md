# Accessibility

This file summarises the accessibility status of the three Stadt.Geschichte.Basel websites. It points to the full statements. It does not replace them.

## Scope

The project runs three websites. Each website has its own statement in German.

| Website                | Statement                                                                                            |
| ---------------------- | ---------------------------------------------------------------------------------------------------- |
| Portal                 | <https://stadtgeschichtebasel.ch/barrierefreiheitserklaerung>                                        |
| Research platform      | <https://forschung.stadtgeschichtebasel.ch/barrierefreiheitserklaerung.html>                         |
| Documentation platform | <https://dokumentation.stadtgeschichtebasel.ch/products/interna/barrierefreiheit/> (this repository) |

The wording of the three statements can differ. The research platform statement of 14 December 2026 is the reference for the shared facts.

## Target

- The target is WCAG 2.2, level AA.
- The sites were built with WCAG 2.1 in mind.
- The project makes no claim of conformance.

## What was tested and when

- During the project, the team evaluated the portal and the research platform against a WCAG 2.1 checklist. See [portal](https://dokumentation.stadtgeschichtebasel.ch/products/coding/portal/#barrierefreiheit) and [research platform](https://dokumentation.stadtgeschichtebasel.ch/products/coding/plattform/#barrierefreiheit).
- These evaluations are historical. They do not prove WCAG 2.2 conformance.
- On 15 December 2026, the team checked this documentation platform on a local build of this repository.
- The check used axe-core 4.14.1 with Google Chrome 159, at 1280 px and 320 CSS px width.
- The check also covered keyboard focus order, the search overlay, the sidebar toggle and horizontal scrolling at 320 CSS px.
- Automated tests find only part of all problems. The check is not proof of conformance.
- The portal and the research platform were not tested again in this check.

## Known limitations

- Portal: The map on the page "Partner" comes from a third party. It is not accessible.
- Research platform: Tables built with DataTables are not fully accessible. Objects without a usable image show a placeholder image. The placeholder has no image description.
- Research platform: The browser loads original files from DaSCH. This statement does not cover DaSCH.
- Documentation platform: PDF files, slides, posters and other third-party material are not optimised.
- Documentation platform: The HTML chapters under `volumes/` are the alternative to the PDF files.
- Documentation platform: Embedded YouTube and Spotify content was not tested.
- Documentation platform: The statement lists the open findings of the check of 15 December 2026.

## Status after 31 December 2026

- The official end date of the project is 31 December 2026.
- After that date, nobody maintains or develops the websites.
- The project gives no promise of training, regular checks or improvements.
- Reports of accessibility problems will not lead to fixes.

## Contact

- Write to <info@stadtgeschichtebasel.ch>.
- The address is expected to stay reachable until the end of 2031.
- The project does not promise a reply.
