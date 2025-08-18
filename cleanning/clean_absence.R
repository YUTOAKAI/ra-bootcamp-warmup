library(tidyverse)
library(readxl)

#RDS形式で保存したデータの読み込み
data_path <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data/original"
student_count_df <- read_rds(file.path(data_path, "student_count_original.rds"))
absence_df <- read_rds(file.path(data_path, "absence_original.rds"))


absence_df <- absence_df %>%
  mutate(
    # 47行ごとに年度を繰り返す
    year = rep(2013:2022, each = 47) 
  ) %>%
  # データの型を適切に変換
  mutate(
    year = as.numeric(year),
    school_place = as.character(school_place),
    absentee_count = as.numeric(absentee_count)
  )  %>%
  select(-matches("blank"))

# 生徒数データの型も確認
student_count_df <- student_count_df %>%
  mutate(
    year = as.numeric(year),
    school_place = as.character(school_place),
    student_count = as.numeric(student_count)
  )

cleaned_df <- left_join(
  absence_df,
  student_count_df,
  by = c("year", "school_place")
)

#年度別・都道府県別に不登校者数の割合を計算し、新たな列として追加
cleaned_df <- cleaned_df %>%
  mutate(absence_rate = (absentee_count / student_count) * 100)

#データをdata/cleaned内にrds形式で適切な名前を付けて保存
base_path_cleaned <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data/cleaned"

write_rds(cleaned_df, file.path(base_path_cleaned, "absence_cleaned.rds"))

cat("データの読み込み、整形、RDS形式での保存が完了しました。\n")
cat(paste0("保存先: ", base_path_cleaned, "\n"))
