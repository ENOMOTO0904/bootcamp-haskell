# 5.1 カリー化関数

『すごいHaskellたのしく学ぼう！』第 5 章「高階関数」の導入と 5.1 節の要約。

## 高階関数とは

- **高階関数**とは、関数を引数として受け取る関数、または関数を戻り値として返す関数である。
- Haskell では、手順を並べて状態を変えていくのではなく、求めたいものが何であるかを定義する。高階関数は、その書き方に欠かせない。

## すべての関数は引数を 1 つだけ取る

- Haskell の関数は、正式にはどれも引数を 1 つだけ取る。複数の引数を取るように見える関数は、**カリー化**されている。
- `max 4 5` は、`(max 4) 5` と同じである。

```haskell
ghci> max 4 5
5
ghci> (max 4) 5
5
```

- `max 4` は、「引数を 1 つ受け取り、それと `4` の大きいほうを返す関数」を返す。その関数に `5` を渡している。
- 型もそう読める。`max :: (Ord a) => a -> a -> a` は、`max :: (Ord a) => a -> (a -> a)` と書いても同じ意味である。「`a` を受け取り、『`a` を受け取って `a` を返す関数』を返す」と読む。
- 型宣言で、引数と戻り値をどちらも `->` で区切るのは、このためである。

<details>
<summary><code>:t</code> で確かめる: 引数を渡すたびに矢印が 1 つ減る（原著外の補足）</summary>

`max 4` の戻り値は関数である。GHCi の `:t` で、引数を 1 つずつ増やして型を見ると確かめられる。

```haskell
ghci> :t max
max :: Ord a => a -> a -> a
ghci> :t max 4
max 4 :: (Ord a, Num a) => a -> a
ghci> :t max 4 5
max 4 5 :: (Ord a, Num a) => a
```

- 引数を 1 つ渡すたびに、型の左端の `a ->` が 1 つ消える。
- 矢印が残っていれば関数、なくなれば値である。`max 4` は `a -> a` なので、「値を 1 つ受け取って値を 1 つ返す関数」である。
- 途中から `Num a` が増えるのは、数値リテラルの `4` を渡したからである。`max` は比較できる型（`Ord`）なら何でも受け取れるが、`4` を渡した時点で「`a` は数でもある」という条件が加わる。文字を渡せば `Num` は付かない。

```haskell
ghci> :t max 'a'
max 'a' :: Char -> Char
```

`max 4` は関数なので、名前を付けて後から使える。

```haskell
ghci> let atLeastFour = max 4
ghci> atLeastFour 5
5
ghci> atLeastFour 1
4
```

Ruby で書くと、次の lambda を返しているのと同じである。

```ruby
at_least_four = ->(x) { [4, x].max }
at_least_four.(5)   # => 5
at_least_four.(1)   # => 4
```

`max 4 5` と書いたときは、この関数を作ってすぐ `5` を渡している。

</details>

## 部分適用

- 関数を、本来より少ない引数で呼び出すと、残りの引数を受け取る関数が返る。これを**部分適用**という。
- 部分適用を使うと、新しい関数をその場で作って、別の関数に渡せる。

```haskell
multThree :: (Num a) => a -> a -> a -> a
multThree x y z = x * y * z
```

- `multThree 3 5 9` は `((multThree 3) 5) 9` である。型は `a -> (a -> (a -> a))` とも書ける。

```haskell
ghci> let multTwoWithNine = multThree 9
ghci> multTwoWithNine 2 3
54
ghci> let multWithEighteen = multTwoWithNine 2
ghci> multWithEighteen 10
180
```

- 引数を省いて書ける場合がある。次の 2 つは同じ関数である。

```haskell
compareWithHundred :: (Num a, Ord a) => a -> Ordering
compareWithHundred x = compare 100 x
```

```haskell
compareWithHundred :: (Num a, Ord a) => a -> Ordering
compareWithHundred = compare 100
```

- `compare 100` は、「数を受け取り、`100` と比べる関数」を返す。それがそのまま求めたい関数なので、両辺の `x` を省ける。

<details>
<summary>再帰と似ているところ、違うところ（原著外の補足）</summary>

カリー化は、第 4 章の再帰と形が似ている。どちらも「1 つだけ処理して、残りを次に渡す」。

```haskell
-- リスト: 先頭 1 つと、残りのリスト
[1,2,3]  ==  1 : (2 : (3 : []))

-- 関数の型: 引数 1 つと、残りの関数
a -> a -> a -> a  ==  a -> (a -> (a -> a))
```

- 再帰は、リストを `(x:xs)` で「先頭と残り」に分けて、残りを次の呼び出しに渡す。
- カリー化された関数は、引数を 1 つ受け取って、残りの引数を待つ関数を返す。
- どちらも右に向かって入れ子になっていて、外側から 1 枚ずつはがしていく。

ただし、仕組みは別物である。

| | 再帰 | カリー化 |
|---|---|---|
| 次に渡す相手 | 自分自身 | 別の関数（残りを待つ関数） |
| 何回続くか | データで決まる（リストの長さなど） | 型で決まる（矢印の数） |
| 止まる条件 | 基底部を自分で書く | 不要（矢印がなくなれば値になる） |

- `multThree 9 2 3` は、`multThree` が自分を 3 回呼んでいるわけではない。`multThree 9` が返した関数に `2` を渡し、それが返した関数に `3` を渡している。
- 回数は型の矢印の数だけと決まっているので、無限に続くことはない。

</details>

## セクション

- 中置関数も部分適用できる。片側にだけ値を置いて丸括弧で囲むと、足りない側を引数として受け取る関数になる。これを**セクション**という。

```haskell
divideByTen :: (Floating a) => a -> a
divideByTen = (/10)

isUpperAlphanum :: Char -> Bool
isUpperAlphanum = (`elem` ['A'..'Z'])
```

- `divideByTen 200` は、`200 / 10`、つまり `(/10) 200` と同じである。
- 例外は `-` である。`(-4)` は「4 を引く関数」ではなく、負の数 `-4` を表す。4 を引く関数は `(subtract 4)` と書く。

## 関数は表示できない

- 部分適用した関数を、GHCi にそのまま入力するとエラーになる。

```haskell
ghci> multThree 3 4
（エラー。No instance for Show (a0 -> a0)）
```

- GHCi は結果を `show` で文字列にして表示する。関数は `Show` 型クラスのインスタンスではないので、表示できない。

## Ruby との違い

<details>
<summary>Ruby のメソッドと、カリー化（原著外の補足）</summary>

Ruby のメソッドは、引数をまとめて受け取る。足りない数で呼ぶと、エラーになる。

```ruby
def mult_three(x, y, z) = x * y * z

mult_three(9)   # ArgumentError (given 1, expected 3)
```

カリー化するには、`curry` を明示的に呼ぶ。

```ruby
m = method(:mult_three).curry
mult_two_with_nine = m[9]
mult_two_with_nine[2][3]   # => 54
```

| | Ruby | Haskell |
|---|---|---|
| 引数の受け取り方 | まとめて受け取る | 1 つずつ受け取る |
| 引数が足りない呼び出し | `ArgumentError` | 残りを受け取る関数が返る |
| カリー化 | `curry` を呼んだときだけ | はじめからすべての関数 |
| 部分適用した関数を呼ぶ | `f[2]`、`f.(2)` | `f 2`（ふつうの関数と同じ） |
| 演算子の片側を固定する | `->(x) { x / 10.0 }` | `(/10)` |

- Haskell では、部分適用した関数とふつうの関数に区別がない。どちらも、関数名のあとに引数を並べて呼ぶ。
- Ruby では、メソッドと `Proc` は別のものである。`Proc` は `call`、`.()`、`[]` で呼ぶ。
- 1.1 節で見た「関数適用はスペースで書く」「引数をカンマで区切らない」という書き方は、カリー化されているからこそ成り立つ。`f a b` は、`f a` が返した関数に `b` を渡している。

</details>
