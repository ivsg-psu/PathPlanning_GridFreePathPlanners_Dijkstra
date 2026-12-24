# README_IMAGES.md

IVSG template: README_IMAGES v1.2 (2026-12-16)

This folder keeps, for the long term, the images the repo's documentation uses: the README and the Markdown documents in `Documents/`. Nothing else goes here.

## What goes here, and what does not

- **Here:** an image the README or a document in `Documents/` links to, kept as long as that document uses it.
- **Not here:** scratch pictures, pictures made for a review or a chat, test output, photos and other large files. A picture made for a review stays outside the repo; it moves here, under its use's name, only when a document keeps it.

## Names: after the image's use, never a work item

- **For a document:** `<DocTopic>_<what>.<ext>`, where `<DocTopic>` is the document's name without `Documentation_Dijkstra_`. Example: `Documents/Documentation_Dijkstra_DemoExplanation_aroundObstacles.md` uses `DemoExplanation_aroundObstacles_lastPanel.png`.
- **For the README:** named after the function it shows, for example `fcn_Dijkstra_findShortestPaths.png`. The README may also use a document's image.
- **Never** a work-item number (W031, T002) in the name.

## Linking and size

Link an image by a relative path from the document, for example:

    ![The shortest path around three obstacles](../Images/DemoExplanation_aroundObstacles_lastPanel.png)

Keep each image small and commit it with the document. Every file must stay under the repo's 20 MB limit; anything larger goes to `LargeData/`, which is never committed.
