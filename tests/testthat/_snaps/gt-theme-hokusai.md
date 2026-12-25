# Hokusai validates data and palette choices

    Code
      gt_theme_hokusai(mtcars)
    Condition
      Error in `gt_theme_hokusai()`:
      ! `data` must be a gt table object

---

    Code
      gt_theme_hokusai(small_tbl(), palette = "unknown")
    Condition
      Error in `gt_theme_hokusai()`:
      ! `palette` must be one of "mountain", "wind", "blossom", and "lake".
      x Got "unknown".

# gridlines can be enabled without changing data or emphasis

    Code
      gt_theme_hokusai(tbl, gridlines = NA)
    Condition
      Error in `gt_theme_hokusai()`:
      ! `gridlines` must be TRUE or FALSE.

---

    Code
      gt_theme_hokusai(tbl, reversed = NA)
    Condition
      Error in `gt_theme_hokusai()`:
      ! `reversed` must be TRUE or FALSE.

