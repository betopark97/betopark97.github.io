# Silhouette and Readability

## Block the silhouette first

For a small UI sprite, start with a fixed transparent canvas such as 24 × 24. Make a one-color silhouette. Get the head, body, and pose legible at native size before drawing eyes, feathers, or accessories. Keep the camera, anchor, and ground line fixed across related poses unless a change is intentional.

## Work in clusters

Build the form from connected groups of pixels before isolated highlights. Prefer a clean staircase on a diagonal; irregular jumps draw attention. Keep enough value contrast to separate the face and pose from both the character and the background. A small shared palette makes states feel like the same character.

::: {.table-responsive}

| Do                                               | Avoid                                                      |
| ------------------------------------------------ | ---------------------------------------------------------- |
| Use posture and a prop to communicate an action. | Rely on a color change alone.                              |
| Check both a dark and a light background.        | Paint the intended UI background into the sprite.          |
| Reserve isolated accents for focal points.       | Scatter single pixels to create detail at the wrong scale. |

:::

## Check at the size people see

Compare the sprite at native size, its intended UI size, and in a row beside the other poses. Hide the labels: the poses should still look different. Inspect a high zoom only after identifying a problem at the target size.

---

[Last modified: 2026-12-04]{.note-modified}
