library(tidyverse)
library(readxl)

base_path1 <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data/original"


student_count_df <- read_excel(file.path(base_path1, "生徒数.xlsx")) %>%
  rename(
    school_place = `都道府県`,
    year = `年度`,
    student_count = `生徒数`
  )

base_path2 <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data" 
absence_data_folder <- file.path(base_path2, "original")

# ----------------------------------------------------------------------------
# 1. 不登校生徒数の複数のExcelファイルを読み込み、結合
# ----------------------------------------------------------------------------

# フォルダ内の全てのExcelファイルパスを取得
absence_files <- list.files(
  path = absence_data_folder,
  pattern = "不登校生徒数.*\\.xlsx$", # 「不登校生徒数」で始まり、「.xlsx」で終わるファイルを検索
  full.names = TRUE
)

# 各ファイルを読み込み、1つのデータフレームに結合
# `map_dfr`関数は、リスト内の各要素に同じ関数を適用し、結果を行方向に結合
absence_df <- absence_files %>%
  map_dfr(~ read_excel(.x) %>%
            rename(
              school_place = `都道府県`,
              absentee_count = `不登校生徒数`))

write_rds(student_count_df, file.path(base_path1, "student_count_original.rds"))

# 不登校生徒数データをRDS形式で保存
write_rds(absence_df, file.path(base_path1, "absence_original.rds"))

cat("データの読み込み、整形、RDS形式での保存が完了しました。\n")
cat(paste0("保存先: ", base_path1, "\n"))
