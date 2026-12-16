-- 都道府県を渡すと、担当する RENOSY の支社を返すモジュール。
-- 支社は練習用に作った架空のもので、実際の拠点とは関係がない。
module RenosyBranch
( prefectures
, prefectureName
, branches
, branchName
, branchIdOf
, branchOfCode
) where

import qualified Data.Map as Map

-- 都道府県番号（1〜47）から都道府県名へのマップ。
prefectures :: Map.Map Int String -- keyはInt、valueはStringのhashとイメージするとわかりやすい。
prefectures = Map.fromList
    [ (1,"北海道")
    , (2,"青森県"), (3,"岩手県"), (4,"宮城県"), (5,"秋田県"), (6,"山形県"), (7,"福島県")
    , (8,"茨城県"), (9,"栃木県"), (10,"群馬県"), (11,"埼玉県"), (12,"千葉県"), (13,"東京都"), (14,"神奈川県")
    , (15,"新潟県"), (16,"富山県"), (17,"石川県"), (18,"福井県"), (19,"山梨県"), (20,"長野県")
    , (21,"岐阜県"), (22,"静岡県"), (23,"愛知県"), (24,"三重県")
    , (25,"滋賀県"), (26,"京都府"), (27,"大阪府"), (28,"兵庫県"), (29,"奈良県"), (30,"和歌山県")
    , (31,"鳥取県"), (32,"島根県"), (33,"岡山県"), (34,"広島県"), (35,"山口県")
    , (36,"徳島県"), (37,"香川県"), (38,"愛媛県"), (39,"高知県")
    , (40,"福岡県"), (41,"佐賀県"), (42,"長崎県"), (43,"熊本県"), (44,"大分県"), (45,"宮崎県"), (46,"鹿児島県")
    , (47,"沖縄県")
    ]

-- 番号から都道府県名を引く。
prefectureName :: Int -> Maybe String -- 999などの辞書にヒットしない場合があるので(Nothingが返る)ためMaybe
prefectureName code = Map.lookup code prefectures

-- 支社 ID（1〜7）から支社名へのマップ。
branches :: Map.Map Int String
branches = Map.fromList
    [ (1,"札幌支社")
    , (2,"仙台支社")
    , (3,"東京支社")
    , (4,"名古屋支社")
    , (5,"大阪支社")
    , (6,"広島支社")
    , (7,"福岡支社")
    ]

-- 支社 ID から支社名を引く。
branchName :: Int -> Maybe String
branchName branchId = Map.lookup branchId branches

-- 支社 ID と、その支社が担当する都道府県番号の対照表。
branchAreas :: [(Int, [Int])]
branchAreas =
    [ (1, [1])
    , (2, [2..7])
    , (3, [8..14] ++ [15,19,20])
    , (4, [16,17,18] ++ [21..24])
    , (5, [25..30])
    , (6, [31..39])
    , (7, [40..47])
    ]

-- 都道府県番号から支社 ID へのマップ。branchAreas を番号ごとにばらして作る。
branchIdsByCode :: Map.Map Int Int
branchIdsByCode = Map.fromList [(code, branchId) | (branchId, codes) <- branchAreas, code <- codes]

-- 都道府県番号から、担当する支社の ID を引く。
branchIdOf :: Int -> Maybe Int
branchIdOf code = Map.lookup code branchIdsByCode

-- 都道府県番号から、担当する支社の名前を引く。番号 → 支社 ID → 支社名とたどる。
branchOfCode :: Int -> Maybe String
branchOfCode code = case branchIdOf code of
    Nothing       -> Nothing
    Just branchId -> branchName branchId
