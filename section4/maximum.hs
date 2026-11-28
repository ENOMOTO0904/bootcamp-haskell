-- 型宣言: 順序を付けられる型 a（Ord のインスタンス）のリストを受け取り、a を 1 つ返す。
maximum' :: (Ord a) => [a] -> a
-- 空リストには最大値がないので、エラーにする。(パターンマッチ)
maximum' [] = error "maximum of empty list"
-- 基底部。要素が 1 つだけなら、その要素が最大値である。
maximum' [x] = x
-- 要素が 2 つ以上のとき。リストを先頭 x と残り xs に分ける。
maximum' (x:xs)
    -- 先頭が、残りの最大値より大きければ、先頭が最大値である。
    | x > maxTail = x
    -- そうでなければ、残りの最大値が全体の最大値である。
    | otherwise = maxTail
    -- 残りのリストの最大値を再帰で求め、maxTail という名前を付ける。
    where maxTail = maximum' xs

