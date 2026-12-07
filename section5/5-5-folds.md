# 5.5 畳み込み、見込みアリ！

『すごいHaskellたのしく学ぼう！』第 5 章「高階関数」の 5.5 節の要約。

## 畳み込みとは

- 4 章の再帰関数には、共通の形があった。空リストを基底部にし、`(x:xs)` パターンで先頭と残りに分け、先頭の要素と残りの結果を組み合わせる。
- この形はとてもよく出てくるので、関数としてまとめられている。それが**畳み込み**（fold）である。畳み込みは、リストを 1 つの値にまとめる。
- 畳み込みは、次の 3 つを受け取る。
  - 2 引数関数
  - **アキュムレータ**（累積値）の初期値
  - 畳み込むリスト
- 2 引数関数は、アキュムレータと、リストの要素 1 つを受け取り、新しいアキュムレータを返す。これをリストの要素がなくなるまで繰り返す。最後に残ったアキュムレータが結果になる。

## 左畳み込み foldl

- `foldl` は、リストを左（先頭）から畳み込む。2 引数関数は、アキュムレータを 1 つ目、要素を 2 つ目に受け取る。

```haskell
sum' :: (Num a) => [a] -> a
sum' xs = foldl (\acc x -> acc + x) 0 xs
```

```haskell
ghci> sum' [3,5,2,1]
11
```

- アキュムレータは、`0`、`3`、`8`、`10`、`11` と変わっていく。

<details>
<summary>foldl の動きの図（原著外の補足）</summary>

`foldl (+) 0 [3,5,2,1]` の動き。箱がアキュムレータ、矢印が 2 引数関数の呼び出しである。

```mermaid
flowchart LR
    A0["初期値 0"] -->|"0 + 3"| A1["3"]
    A1 -->|"3 + 5"| A2["8"]
    A2 -->|"8 + 2"| A3["10"]
    A3 -->|"10 + 1"| A4["結果 11"]
```

- リストの要素を、左から順に 1 つずつ使う。
- 矢印 1 本が、ラムダ式 `\acc x -> acc + x` の 1 回の呼び出しに当たる。`acc` が左の箱、`x` がリストの要素である。

</details>

<details>
<summary><code>\acc x -> acc + x</code> と <code>(b -> a -> b)</code> の読み方（原著外の補足）</summary>

`\` はラムダ式の始まりの記号で、`acc` はその 1 つ目の引数の名前である。`acc` は accumulator の略で、ただの引数名なので、ほかの名前でも動く。

`foldl` は、このラムダ式を要素ごとに 1 回ずつ呼ぶ。返した値が、次の呼び出しの `acc` になる。

| 呼び出し | `acc` に入る値 | `x` に入る値 | 返す値 |
|---|---|---|---|
| 1 回目 | 0（初期値） | 3 | 3 |
| 2 回目 | 3 | 5 | 8 |
| 3 回目 | 8 | 2 | 10 |
| 4 回目 | 10 | 1 | 11 |

型は次のとおりである。

```haskell
foldl :: (b -> a -> b) -> b -> [a] -> b
--        ^    ^    ^     ^    ^      ^
--        acc  要素  新acc  初期値 リスト 結果
```

- `(b -> a -> b)` は、「アキュムレータと要素を受け取って、新しいアキュムレータを返す関数」である。
- 1 つ目の引数と戻り値が同じ `b` なのは、返した値が次の回の `acc` になるからである。ちがう型を返すと、型エラーになる。

```haskell
ghci> foldl (\acc x -> show (acc + x)) 0 [1,2,3]
（エラー。No instance for Num String）
```

- 要素の型 `a` と、アキュムレータの型 `b` は、ちがってもよい。`x` は材料で、`acc` は作りかけの結果である。`sum` のように同じ型になるのは、むしろ特別な場合である。

```haskell
ghci> foldl (\acc x -> acc + length x) 0 ["ab", "cde", "f"]
6
ghci> let length' = foldl (\acc _ -> acc + 1) 0
ghci> length' "hello"
5
```

- `foldr` は `(a -> b -> b)` で、順番が逆である。どちらが `acc` か迷ったら、戻り値と同じ文字のほうが `acc` である。

Ruby の `inject` でも、要素と `acc` の型はちがってよい。ただし、「ブロックは次の `acc` を返す」という約束を破っても、実行するまでわからない。

```ruby
%w[apple banana cherry].inject(0) { |acc, x| acc + x.size }   # => 17
[1, 2, 3].inject({}) { |acc, x| acc[x] = x * 2 }
# ブロックが返すのは代入した値なので、2 回目の acc が 2 になり、NoMethodError
```

</details>

<details>
<summary><code>:t foldl</code> に出てくる <code>t</code> と <code>Foldable</code>（原著外の補足）</summary>

GHCi で型を見ると、本とはちがう形で表示される。

```haskell
ghci> :t foldl
foldl :: Foldable t => (b -> a -> b) -> b -> t a -> b
ghci> :t foldl @[]
foldl @[] :: Foldable [] => (b -> a -> b) -> b -> [a] -> b
```

- `t` は、入れ物の種類を表す型変数である。`t a` は「`a` が入った入れ物 `t`」で、リストなら `[a]` になる。`:t` に `t a` が出てきたら、`[a]` に読み替えればよい。
- `Foldable` は型ではなく、型クラスである。`=>` の左にあるのが型クラス、右にあるのが型である。`Foldable t =>` は、「`t` は畳み込める入れ物であること」という条件である。
- 本が書かれたころの `foldl` はリスト専用だった。いまは、集合や `Maybe` などにも使える。

```haskell
ghci> foldl (+) 0 (Just 5)
5
```

`Foldable` になる条件は、`:i Foldable` で見られる。

```haskell
type Foldable :: (* -> *) -> Constraint
  {-# MINIMAL foldMap | foldr #-}
```

| 条件 | 内容 |
|---|---|
| 入れ物であること | 中身の型を 1 つ受け取る型である（`* -> *`） |
| `foldr` があること | `foldMap` か `foldr` のどちらかが定義されている |

- `foldr` が 1 つあれば、`foldl`、`length`、`sum`、`elem`、`maximum` などは既定の実装で使える。「リストを 1 回たどって何かを返す処理は、どれも畳み込みで書ける」ことを、そのまま仕組みにしたものである。
- Ruby の `Enumerable` と同じ作りである。`each` を 1 つ定義すれば、`inject`、`include?`、`max` などが使える。

| | 自分で定義するもの | 使えるようになるもの |
|---|---|---|
| Ruby の `Enumerable` | `each` | `inject`、`include?`、`max`、`count` など |
| Haskell の `Foldable` | `foldr`（または `foldMap`） | `foldl`、`elem`、`maximum`、`length` など |

- `Foldable` には `map` や `filter` が含まれない。約束するのは「中身を取り出して 1 つの値にまとめられる」ことだけである。

</details>

- カリー化を使うと、もっと短く書ける。`\acc x -> acc + x` は `(+)` と同じである。また、`foldl (+) 0` は「リストを受け取る関数」を返すので、両辺の `xs` を省ける。

```haskell
sum' :: (Num a) => [a] -> a
sum' = foldl (+) 0
```

- `elem` も左畳み込みで書ける。アキュムレータは真偽値である。

```haskell
elem' :: (Eq a) => a -> [a] -> Bool
elem' y ys = foldl (\acc x -> if x == y then True else acc) False ys
```

- 初期値は `False` である。「まだ見つかっていない」と仮定して始める。空リストを畳み込むと、結果は初期値そのものになる。
- 要素が探している値と等しければ、アキュムレータを `True` にする。等しくなければ、アキュムレータをそのままにする。

## 右畳み込み foldr

- `foldr` は、リストを右（末尾）から畳み込む。2 引数関数の引数の順番は、`foldl` と逆である。要素を 1 つ目、アキュムレータを 2 つ目に受け取る。
- アキュムレータは、数や真偽値だけでなく、リストでもよい。`map` は右畳み込みで書ける。

```haskell
map' :: (a -> b) -> [a] -> [b]
map' f xs = foldr (\x acc -> f x : acc) [] xs
```

- `map' (+3) [1,2,3]` は、右から進む。`3` に `(+3)` を適用した `6` を、アキュムレータ `[]` の先頭に付けて `[6]` にする。次に `2` から `5` を作って `[5,6]`、最後に `[4,5,6]` になる。

<details>
<summary>foldr の動きの図（原著外の補足）</summary>

`map' (+3) [1,2,3]`、つまり `foldr (\x acc -> x + 3 : acc) [] [1,2,3]` の動き。

```mermaid
flowchart LR
    A0["初期値 []"] -->|"要素 3 を使う"| A1["[6]"]
    A1 -->|"要素 2 を使う"| A2["[5,6]"]
    A2 -->|"要素 1 を使う"| A3["結果 [4,5,6]"]
```

- リストの要素を、右から順に `3`、`2`、`1` と使う。
- 右から進み、できた値を先頭に付けていくので、結果の順番は元のリストと同じになる。

</details>

- 左畳み込みでも書けるが、`++` を使うことになる。

```haskell
map' f xs = foldl (\acc x -> acc ++ [f x]) [] xs
```

- `++` は `:` よりずっと遅い。だから、リストから新しいリストを作るときは、ふつう右畳み込みを使う。
- もう 1 つちがいがある。右畳み込みは無限リストに使えるが、左畳み込みは使えない。
- リストを 1 回たどって何かを返す処理は、どれも畳み込みで書ける。畳み込みは、`map` や `filter` と並んで、関数型プログラミングでいちばんよく使う道具である。

## foldr が無限リストに使える理由

- `foldr` の定義は、次のようになっている。

```haskell
foldr f acc []     = acc
foldr f acc (x:xs) = f x (foldr f acc xs)
```

- `f` に渡す 2 つ目の引数は、残りのリストを畳み込んだ結果である。遅延評価なので、`f` がその引数を使わなければ、残りの畳み込みは実行されない。

```haskell
containsThree :: [Int] -> Bool
containsThree = foldr (\x rest -> if x == 3 then True else rest) False
```

- `containsThree [1..]` は `True` を返す。`3` が見つかった時点で `rest` を使わずに `True` を返すので、それより先は評価されない。
- `foldl` の定義は、次のようになっている。

```haskell
foldl f acc []     = acc
foldl f acc (x:xs) = foldl f (f acc x) xs
```

- `foldl` は、リストの終わりに着くまで自分を呼び続ける。無限リストには終わりがないので、結果が返らない。

## foldl1 と foldr1

- `foldl1` と `foldr1` は、初期値を渡さなくてよい。リストの最初（`foldr1` は最後）の要素を初期値にして、その隣の要素から畳み込みを始める。
- `sum` は、`foldl1 (+)` と書ける。
- 要素が 1 つ以上あることを前提にしているので、空リストを渡すと実行時にエラーになる。`foldl` と `foldr` は、空リストでも動く。
- 畳み込みを書くときは、空リストを渡したらどうなるべきかを考える。空リストに対して意味がない処理なら、`foldl1` か `foldr1` を使える。

## 標準ライブラリの関数を畳み込みで書く

```haskell
maximum' :: (Ord a) => [a] -> a
maximum' = foldr1 (\x acc -> if x > acc then x else acc)

reverse' :: [a] -> [a]
reverse' = foldl (\acc x -> x : acc) []

product' :: (Num a) => [a] -> a
product' = foldr1 (*)

filter' :: (a -> Bool) -> [a] -> [a]
filter' p = foldr (\x acc -> if p x then x : acc else acc) []

head' :: [a] -> a
head' = foldr1 (\x _ -> x)

last' :: [a] -> a
last' = foldl1 (\_ x -> x)
```

- `head` はパターンマッチで書くほうがよい。畳み込みでも書ける、という例である。
- `reverse'` は、空リストを初期値にして、左から順に、要素をアキュムレータの先頭に付けていく。`\acc x -> x : acc` は、`:` の引数を入れ替えたものなので、`foldl (flip (:)) []` とも書ける。

## 畳み込みを式の形で見る

- 2 引数関数を `f`、初期値を `z` とする。`[3,4,5,6]` の右畳み込みは、次の式と同じである。

```haskell
f 3 (f 4 (f 5 (f 6 z)))
```

- `f` が `+`、`z` が `0` なら、`3 + (4 + (5 + (6 + 0)))` である。
- 2 引数関数を `g` とすると、左畳み込みは次の式と同じである。

```haskell
g (g (g (g z 3) 4) 5) 6
```

- `g` が `flip (:)`、`z` が `[]` なら、結果は `[6,5,4,3]` になる。

<details>
<summary>第 4 章の再帰と、畳み込みを式で比べる（原著外の補足）</summary>

`sum'` を、第 4 章の再帰と、畳み込みで書く。

```haskell
-- 再帰版
sum' []     = 0
sum' (x:xs) = x + sum' xs

-- 畳み込み版
sum' xs = foldl (\acc x -> acc + x) 0 xs
```

| 再帰版で書いたもの | 畳み込み版では |
|---|---|
| `sum' [] = 0` の `0` | 初期値の `0` |
| `x + ...` という組み合わせ方 | `\acc x -> acc + x` |
| `[]` と `(x:xs)` の場合分け | 書かない。`foldl` の中にある |
| `sum' xs` と自分を呼ぶこと | 書かない。`foldl` の中にある |

`[3,5,2,1]` で展開すると、答えは同じだが、括弧の寄り方がちがう。

```haskell
sum' [3,5,2,1]                  -- 再帰版
= 3 + sum' [5,2,1]
= 3 + (5 + sum' [2,1])
= 3 + (5 + (2 + sum' [1]))
= 3 + (5 + (2 + (1 + sum' [])))
= 3 + (5 + (2 + (1 + 0)))
= 11
```

```haskell
foldl (+) 0 [3,5,2,1]           -- 畳み込み版
= foldl (+) (0 + 3) [5,2,1]
= foldl (+) ((0 + 3) + 5) [2,1]
= foldl (+) (((0 + 3) + 5) + 2) [1]
= foldl (+) ((((0 + 3) + 5) + 2) + 1) []
= (((0 + 3) + 5) + 2) + 1
= 11
```

再帰版の右に寄った入れ子は、`foldr` の形である。第 4 章の再帰をそのまま関数にしたのが `foldr` で、途中の結果を引数で持ち回る再帰が `foldl` に当たる。

```haskell
sum'        (x:xs) = x + sum' xs
foldr f acc (x:xs) = f x (foldr f acc xs)     -- f を + にすれば同じ

sumAcc  acc (x:xs) = sumAcc  (acc + x) xs     -- sumAcc acc [] = acc
foldl f acc (x:xs) = foldl f (f acc x) xs     -- f を + にすれば同じ
```

| 再帰の書き方 | 対応する畳み込み |
|---|---|
| 先頭と「残りの結果」を組み合わせる（第 4 章の形） | `foldr` |
| 途中の結果を引数で持ち回る | `foldl`（Ruby の `inject` はこちら） |

順番で結果が変わる演算では、`foldl` と `foldr` の答えがちがう。

```haskell
ghci> foldl (-) 10 [1,2,3]    -- ((10 - 1) - 2) - 3
4
ghci> foldr (-) 10 [1,2,3]    -- 1 - (2 - (3 - 10))
-8
```

- 畳み込みは糖衣構文ではなく、再帰で定義されたふつうの関数である。糖衣構文は文法で、自分では作れない（`[1,2,3]` は `1:2:3:[]` の糖衣構文）。`foldr` は、上の 2 行で自分でも定義できる。
- 畳み込みにしても、速くはならない。中身は手で書いた再帰と同じである。目的は、読みやすさと書きまちがいの少なさである。
- 速さが変わるのは、選び方による。リストを作るときに `foldl` と `++` を使うと、`foldr` と `:` より遅い。

</details>

## スキャン

- `scanl` と `scanr` は、`foldl` と `foldr` に似ているが、アキュムレータの途中経過をすべてリストにして返す。
- `scanl1` と `scanr1` は、`foldl1` と `foldr1` に対応する。

```haskell
ghci> scanl (+) 0 [3,5,2,1]
[0,3,8,10,11]
ghci> scanr (+) 0 [3,5,2,1]
[11,8,3,1,0]
ghci> scanl1 (\acc x -> if x > acc then x else acc) [3,4,5,3,7,9,2,1]
[3,4,5,5,7,9,9,9]
ghci> scanl (flip (:)) [] [3,2,1]
[[],[3],[2,3],[1,2,3]]
```

- `scanl` では、最終結果がリストの最後の要素になる。`scanr` では、先頭の要素になる。
- スキャンは、畳み込みで書ける処理の途中経過を見たいときに使う。
- 例: 自然数の平方根を小さいほうから足していくとき、合計が 1000 を超えるのは何個目か。

```haskell
sqrtSums :: Int
sqrtSums = length (takeWhile (<1000) (scanl1 (+) (map sqrt [1..]))) + 1
```

```haskell
ghci> sqrtSums
131
ghci> sum (map sqrt [1..131])
1005.0942035344083
ghci> sum (map sqrt [1..130])
993.6486803921487
```

- 合計の途中経過を `scanl1` でリストにし、1000 より小さいものがいくつあるかを数える。それに 1 を足した数が答えである。
- ここで `filter` ではなく `takeWhile` を使うのは、`filter` が無限リストでは終わらないからである。リストが小さい順に並んでいることを `filter` は知らないので、最後まで調べようとする。`takeWhile` は、1000 以上の合計が最初に出たところで止まる。

## Ruby との違い

<details>
<summary>Ruby の inject と、Haskell の畳み込み（原著外の補足）</summary>

`foldl` は、Ruby の `inject`（`reduce`）にそのまま対応する。4.4 節で見た「初期値とブロック」の組が、畳み込みの「初期値と 2 引数関数」である。

```ruby
[3, 5, 2, 1].inject(0) { |acc, x| acc + x }   # => 11
[3, 5, 2, 1].inject(:+)                       # => 11
```

| Haskell | Ruby |
|---|---|
| `foldl (\acc x -> acc + x) 0 xs` | `xs.inject(0) { \|acc, x\| acc + x }` |
| `foldl (+) 0 xs` | `xs.inject(0, :+)` |
| `foldl1 (+) xs` | `xs.inject(:+)` |
| `foldr f z xs` | `xs.reverse.inject(z) { \|acc, x\| f.(x, acc) }` |
| `scanl (+) 0 xs` | 専用のメソッドはない |

ちがいは 3 つある。

- **右畳み込みがない。** Ruby の `inject` は左からだけである。右から畳み込むには、先に `reverse` する。
- **空のリストでの動き。** `foldl1 (+) []` は実行時にエラーになる。Ruby の `[].inject(:+)` は `nil` を返す。
- **無限リスト。** Haskell の `foldr` は、2 引数関数が残りを使わなければ途中で止まる。Ruby の `inject` は、かならず最後までたどる。途中で止めたいときは、`find` や `include?` のような別のメソッドを使う。

```ruby
(1..).lazy.include?(3)   # => true
```

スキャンに当たるメソッドは、Ruby にはない。途中経過がほしいときは、自分で配列に入れていく。

```ruby
[3, 5, 2, 1].each_with_object([0]) { |x, acc| acc << acc.last + x }   # => [0, 3, 8, 10, 11]
```

</details>
