library(tidyverse)
library(readxl)


data_path <- "C:/Users/akaiy/OneDrive/デスクトップ/RA/working directory/data/original"
class_df <- read_rds(file.path(data_path, "class_original.rds"))

#totalの列を消去 列名を加工したいときは colnames() を使う
class_df2 <-  str_remove(colnames(class_df), "total")
library(dplyr)

class_df2 <- class_df %>% 
  select(-totall)   # total列を削除

class_df3 <- class_df2 %>%
  mutate(new_col = rep(1:47, length.out = n()))%>%
  arrange(new_col)



library(tidyr)
library(stringr)

df_long <- class_df3 %>%
  mutate(across(ends_with("class"), as.numeric)) %>% 
  pivot_longer(
    cols = ends_with("class"),       # 学級数の列を縦に
    names_to = "class_label",
    values_to = "school_count"
  ) %>%
  mutate(
    # 列名から学級数を抽出（数字部分）
    class_num = str_extract(class_label, "[0-9]+(\\～[0-9]+)?"),
    # "2-3" の場合は平均値、それ以外はそのまま数値化
    class_num = ifelse(
      str_detect(class_num, "～"),
      map_dbl(str_split(class_num, "～"), ~ mean(as.numeric(.x))),
      as.numeric(class_num)
    ),
    # 学級数 × 学校数
    class_x_school = class_num * school_count
  )

#学級数×学校数の合計の列を追加
long_df2 <- df_long %>%
  group_by(year, class_place) %>%
  mutate(total_class_x_school = sum(class_x_school, na.rm = TRUE)) %>%
  ungroup()

library(dplyr)

df_summary <- long_df2 %>%
  group_by(prefecture = class_place, year) %>%  # 都道府県と年度でグループ化
  summarise(
    total_class_num = sum(class_x_school, na.rm = TRUE)  # 学級数×学校数の合計
  ) %>%
  ungroup()

library(dplyr)
library(stringr)

# 都道府県の順序を指定（県名なし）
pref_order <- c("北海道", "青森", "岩手", "宮城", "秋田", "山形", "福島", 
                "茨城", "栃木", "群馬", "埼玉", "千葉", "東京", "神奈川",
                "新潟", "富山", "石川", "福井", "山梨", "長野", 
                "岐阜", "静岡", "愛知", "三重", 
                "滋賀", "京都", "大阪", "兵庫", "奈良", "和歌山",
                "鳥取", "島根", "岡山", "広島", "山口",
                "徳島", "香川", "愛媛", "高知",
                "福岡", "佐賀", "長崎", "熊本", "大分", "宮崎", "鹿児島", "沖縄")

df_summary2 <- df_summary %>%
  # 「県」を削除して表記を統一
  mutate(prefecture = str_replace(prefecture, "県", "")) %>%
  # factor にして順序付け
  mutate(prefecture = factor(prefecture, levels = pref_order)) %>%
  # 並べ替え
  arrange(prefecture, year)

write_rds(df_summary2,file.path(base_path,"class_clean_rds"))





