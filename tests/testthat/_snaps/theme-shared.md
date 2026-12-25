# a bad palette or density names the argument and the theme

    Code
      gt_theme_hokusai(small_tbl(), palette = "lakes")
    Condition
      Error in `gt_theme_hokusai()`:
      ! `palette` must be one of "mountain", "wind", "blossom", and "lake".
      x Got "lakes".
    Code
      gt_theme_hokusai(small_tbl(), palette = c("wind", "lake"))
    Condition
      Error in `gt_theme_hokusai()`:
      ! `palette` must be a single string.
    Code
      gt_theme_hokusai(small_tbl(), palette = 1)
    Condition
      Error in `gt_theme_hokusai()`:
      ! `palette` must be a single string.
    Code
      gt_theme_ekio_dashboard(small_tbl(), palette = "lakes")
    Condition
      Error in `gt_theme_ekio_dashboard()`:
      ! `palette` must be one of "mountain", "wind", "blossom", and "lake".
      x Got "lakes".
    Code
      gt_theme_ekio_dashboard(small_tbl(), density = "tight")
    Condition
      Error in `gt_theme_ekio_dashboard()`:
      ! `density` must be one of "compact" and "dense".
      x Got "tight".
    Code
      gt_theme_ekio_dashboard(small_tbl(), density = NA_character_)
    Condition
      Error in `gt_theme_ekio_dashboard()`:
      ! `density` must be a single string.

