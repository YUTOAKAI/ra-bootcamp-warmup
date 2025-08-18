install.packages("tidyverse")

library("tidyverse")
library(readxl)
library(openxlsx)

base_path1 <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data/original"

base_path2 <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data"

class_data_folder <- file.path(base_path2, "original")

#元のデータの形でどのようにデータを結合するコードを書けばよかったのかわからなかったため、
#元のデータの列を整理しました。
# データの読み込みと結合
class_files <- list.files(
  path = class_data_folder,
  pattern = "datacopy.*\\.xlsx$",
  full.names = TRUE
)

# 各ファイルを読み込む際に、列のデータ型を明示的に指定
class_df <- class_files %>%
  map_dfr(~ read_excel(.x, col_types = "text")) # 全ての列を文字列として読み込む

# 必要に応じて、数値に変換
class_df <- class_df %>%
  mutate(across(starts_with("1 class"), as.numeric))

#RDSとしてデータを保存
write_rds(class_df,file.path(base_path1,"class_original.rds"))