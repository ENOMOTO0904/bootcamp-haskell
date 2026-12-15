-- 都道府県を渡すと、担当する RENOSY の支社を返すモジュール（第 7 章の data を使った版）。
-- 支社は練習用に作った架空のもので、実際の拠点とは関係がない。
-- 第 6 章の版は section6/RenosyBranch.hs にある。
module RenosyBranch
( Prefecture(..)
, Branch(..)
, prefectureName
, prefectureCode
, prefectureFromCode
, branchName
, branchId
, branchFromId
, branchOf
, prefecturesOf
, branchNameOfCode
) where

import qualified Data.Map as Map

-- 都道府県。都道府県番号（1〜47）の順に並べてある。
-- この並び順が、Enum の順番（レンジや番号）と、Ord の大小になる。
data Prefecture
    = Hokkaido
    | Aomori | Iwate | Miyagi | Akita | Yamagata | Fukushima
    | Ibaraki | Tochigi | Gunma | Saitama | Chiba | Tokyo | Kanagawa
    | Niigata | Toyama | Ishikawa | Fukui | Yamanashi | Nagano
    | Gifu | Shizuoka | Aichi | Mie
    | Shiga | Kyoto | Osaka | Hyogo | Nara | Wakayama
    | Tottori | Shimane | Okayama | Hiroshima | Yamaguchi
    | Tokushima | Kagawa | Ehime | Kochi
    | Fukuoka | Saga | Nagasaki | Kumamoto | Oita | Miyazaki | Kagoshima
    | Okinawa
    deriving (Eq, Ord, Show, Enum, Bounded)

-- 支社。支社 ID（1〜7）の順に並べてある。
data Branch
    = SapporoBranch
    | SendaiBranch
    | TokyoBranch
    | NagoyaBranch
    | OsakaBranch
    | HiroshimaBranch
    | FukuokaBranch
    deriving (Eq, Ord, Show, Enum, Bounded)

-- 都道府県から、担当する支社を返す。
-- 引数が Prefecture 型なので、渡せる値は 47 個だけである。だから Maybe が要らない。
branchOf :: Prefecture -> Branch
branchOf p
    | p == Hokkaido                                                  = SapporoBranch
    | p `elem` [Aomori .. Fukushima]                                 = SendaiBranch
    | p `elem` [Ibaraki .. Kanagawa] ++ [Niigata, Yamanashi, Nagano] = TokyoBranch
    | p `elem` [Toyama, Ishikawa, Fukui] ++ [Gifu .. Mie]            = NagoyaBranch
    | p `elem` [Shiga .. Wakayama]                                   = OsakaBranch
    | p `elem` [Tottori .. Kochi]                                    = HiroshimaBranch
    | otherwise                                                      = FukuokaBranch

-- 支社から、担当する都道府県の一覧を返す。branchOf から逆向きに求める。
prefecturesOf :: Branch -> [Prefecture]
prefecturesOf branch = filter (\p -> branchOf p == branch) [minBound .. maxBound]

-- 都道府県番号（1〜47）。定義の順番から決まる。fromEnum は 0 から数えるので、1 を足す。
prefectureCode :: Prefecture -> Int
prefectureCode p = fromEnum p + 1

-- 支社 ID（1〜7）。
branchId :: Branch -> Int
branchId b = fromEnum b + 1

-- 番号から都道府県を引く。Int は 1〜47 以外の値も取れるので、Maybe を返す。
prefectureFromCode :: Int -> Maybe Prefecture
prefectureFromCode code = Map.lookup code prefecturesByCode

prefecturesByCode :: Map.Map Int Prefecture
prefecturesByCode = Map.fromList [(prefectureCode p, p) | p <- [minBound .. maxBound]]

-- 支社 ID から支社を引く。
branchFromId :: Int -> Maybe Branch
branchFromId n = Map.lookup n branchesById

branchesById :: Map.Map Int Branch
branchesById = Map.fromList [(branchId b, b) | b <- [minBound .. maxBound]]

-- 都道府県番号から、担当する支社の名前を引く。
-- 番号 → 都道府県 → 支社 → 支社名とたどる。番号が範囲外なら Nothing のままになる。
branchNameOfCode :: Int -> Maybe String
branchNameOfCode code = fmap (branchName . branchOf) (prefectureFromCode code)

-- 支社の日本語名。
branchName :: Branch -> String
branchName SapporoBranch   = "札幌支社"
branchName SendaiBranch    = "仙台支社"
branchName TokyoBranch     = "東京支社"
branchName NagoyaBranch    = "名古屋支社"
branchName OsakaBranch     = "大阪支社"
branchName HiroshimaBranch = "広島支社"
branchName FukuokaBranch   = "福岡支社"

-- 都道府県の日本語名。
prefectureName :: Prefecture -> String
prefectureName Hokkaido  = "北海道"
prefectureName Aomori    = "青森県"
prefectureName Iwate     = "岩手県"
prefectureName Miyagi    = "宮城県"
prefectureName Akita     = "秋田県"
prefectureName Yamagata  = "山形県"
prefectureName Fukushima = "福島県"
prefectureName Ibaraki   = "茨城県"
prefectureName Tochigi   = "栃木県"
prefectureName Gunma     = "群馬県"
prefectureName Saitama   = "埼玉県"
prefectureName Chiba     = "千葉県"
prefectureName Tokyo     = "東京都"
prefectureName Kanagawa  = "神奈川県"
prefectureName Niigata   = "新潟県"
prefectureName Toyama    = "富山県"
prefectureName Ishikawa  = "石川県"
prefectureName Fukui     = "福井県"
prefectureName Yamanashi = "山梨県"
prefectureName Nagano    = "長野県"
prefectureName Gifu      = "岐阜県"
prefectureName Shizuoka  = "静岡県"
prefectureName Aichi     = "愛知県"
prefectureName Mie       = "三重県"
prefectureName Shiga     = "滋賀県"
prefectureName Kyoto     = "京都府"
prefectureName Osaka     = "大阪府"
prefectureName Hyogo     = "兵庫県"
prefectureName Nara      = "奈良県"
prefectureName Wakayama  = "和歌山県"
prefectureName Tottori   = "鳥取県"
prefectureName Shimane   = "島根県"
prefectureName Okayama   = "岡山県"
prefectureName Hiroshima = "広島県"
prefectureName Yamaguchi = "山口県"
prefectureName Tokushima = "徳島県"
prefectureName Kagawa    = "香川県"
prefectureName Ehime     = "愛媛県"
prefectureName Kochi     = "高知県"
prefectureName Fukuoka   = "福岡県"
prefectureName Saga      = "佐賀県"
prefectureName Nagasaki  = "長崎県"
prefectureName Kumamoto  = "熊本県"
prefectureName Oita      = "大分県"
prefectureName Miyazaki  = "宮崎県"
prefectureName Kagoshima = "鹿児島県"
prefectureName Okinawa   = "沖縄県"
