# 6.2 標準モジュールの関数で問題を解く

『すごいHaskellたのしく学ぼう！』第 6 章「モジュール」の 6.2 節の要約。

標準ライブラリのモジュールには、コードを簡単にしてくれる関数がたくさんある。`Data.List` と `Data.Char` の関数を使って、5 つの問題を解く。

## 単語を数える

- 文字列の中で、それぞれの単語が何回出てくるかを数える。`Data.List` の 3 つの関数を使う。

| 関数 | 働き |
|---|---|
| `words` | 文字列を、空白で区切られた単語のリストにする |
| `group` | 隣り合う同じ要素を、1 つのリストにまとめる |
| `sort` | リストを小さい順に並べ替える |

```haskell
ghci> words "hey these           are    the words in this sentence"
["hey","these","are","the","words","in","this","sentence"]
ghci> group [1,1,1,1,2,2,2,2,3,3,2,2,2,5,6,7]
[[1,1,1,1],[2,2,2,2],[3,3],[2,2,2],[5],[6],[7]]
ghci> group ["boom","bip","bip","boom","boom"]
[["boom"],["bip","bip"],["boom","boom"]]
```

- `group` がまとめるのは、隣り合う要素だけである。離れたところにある同じ要素は、別のリストになる。先に `sort` で並べ替えておけば、同じ要素が隣り合う。

```haskell
import Data.List

wordNums :: String -> [(String,Int)]
wordNums = map (\ws -> (head ws, length ws)) . group . sort . words
```

```haskell
ghci> wordNums "wa wa wee wa"
[("wa",3),("wee",1)]
```

- 関数合成なので、右から読む。単語に分け、並べ替え、同じ単語をまとめ、それぞれのまとまりを「単語と個数」の組にする。

<details>
<summary><code>wordNums</code> の動きを 1 段ずつ追う（原著外の補足）</summary>

`wordNums "wa wa wee wa"` で、値は右の関数から順に通り抜ける。

| 段 | 適用する関数 | 結果 |
|---|---|---|
| 0 | （入力） | `"wa wa wee wa"` |
| 1 | `words` | `["wa","wa","wee","wa"]` |
| 2 | `sort` | `["wa","wa","wa","wee"]` |
| 3 | `group` | `[["wa","wa","wa"],["wee"]]` |
| 4 | `map (\ws -> (head ws, length ws))` | `[("wa",3),("wee",1)]` |

- 型で見ると、`String` → `[String]` → `[String]` → `[[String]]` → `[(String,Int)]` とつながっている。5.7 節の「出口と入口の型が合えば、つなげられる」のとおりである。
- ポイントフリースタイルで書いているので、引数の文字列は定義に出てこない。
- `head` は、空リストに使うと実行時エラーになる（1.3 節）。ここでは安全である。`group` が返すリストの要素は、かならず 1 つ以上の要素を持つからである。ただし、いまの GHC は `head` を使うと警告を出す（9.14 で確認）。

</details>

## 干し草の山から針を探す

- あるリスト（針）が、別のリスト（干し草の山）の中に含まれているかを調べる。たとえば、`[3,4]` は `[1,2,3,4,5]` に含まれるが、`[2,5]` は含まれない。

| 関数 | 働き |
|---|---|
| `tails` | リストに `tail` を繰り返し適用した結果を、すべて並べる |
| `isPrefixOf` | 1 つ目のリストが、2 つ目のリストの先頭にあるかを調べる |
| `any` | 述語を満たす要素が、リストに 1 つでもあるかを調べる |

```haskell
ghci> tails "party"
["party","arty","rty","ty","y",""]
ghci> "hawaii" `isPrefixOf` "hawaii joe"
True
ghci> "haha" `isPrefixOf` "ha"
False
ghci> any (> 4) [1,2,3]
False
ghci> any (=='F') "Frank Sobotka"
True
```

```haskell
import Data.List

isIn :: (Eq a) => [a] -> [a] -> Bool
needle `isIn` haystack = any (needle `isPrefixOf`) (tails haystack)
```

```haskell
ghci> "art" `isIn` "party"
True
ghci> [1,2] `isIn` [1,3,5]
False
```

- 干し草の山の `tails` を作り、そのどれかが針で始まっているかを調べる。`"party"` の `tails` のうち、`"arty"` が `"art"` で始まるので、`True` になる。
- この関数は、`Data.List` に `isInfixOf` という名前ですでにある。

## シーザー暗号

- **シーザー暗号**は、文字をアルファベット上で決まった数だけずらして、文章を暗号化する方法である。ここでは、アルファベットに限らず、Unicode 文字全体でずらす。
- `Data.Char` の `ord` は文字を数（文字コード）に変え、`chr` は数を文字に変える。

```haskell
ghci> ord 'a'
97
ghci> chr 97
'a'
ghci> map ord "abcdefgh"
[97,98,99,100,101,102,103,104]
```

```haskell
import Data.Char

encode :: Int -> String -> String
encode offset msg = map (\c -> chr $ ord c + offset) msg

decode :: Int -> String -> String
decode shift msg = encode (negate shift) msg
```

```haskell
ghci> encode 3 "hey mark"
"kh|#pdun"
ghci> decode 3 "kh|#pdun"
"hey mark"
```

- 暗号化は、それぞれの文字を数に変え、ずらす数を足して、文字に戻す。ラムダ式の部分は、関数合成で `(chr . (+ offset) . ord)` とも書ける。
- 復号は、逆向きに同じ数だけずらせばよい。

## 正格な左畳み込み

- 5.5 節の `foldl` は、大きなリストに使うと、スタックオーバーフローを起こすことがある。

```haskell
ghci> foldl (+) 0 (replicate 100000000 1)
（スタックオーバーフロー）
```

- 原因は遅延評価である。`foldl` は、アキュムレータを途中で計算しない。「あとで計算する」という約束（**サンク**）を積み上げていき、最後にまとめて計算する。約束が多すぎると、スタックがあふれる。
- `Data.List` の `foldl'` は、**正格**な左畳み込みである。アキュムレータを 1 段ごとに計算するので、約束が積み上がらない。

```haskell
ghci> foldl' (+) 0 (replicate 1000000 1)
1000000
```

- `foldl` でスタックオーバーフローが起きたら、`foldl'` に替える。`foldl1` にも、正格版の `foldl1'` がある。

<details>
<summary>サンクが積み上がる様子を式で見る（原著外の補足）</summary>

5.5 節で `foldl (+) 0 [3,5,2,1]` を展開したとき、足し算は最後の行まで 1 回も実行されていなかった。

```haskell
foldl (+) 0 [1,2,3]
= foldl (+) (0 + 1) [2,3]
= foldl (+) ((0 + 1) + 2) [3]
= foldl (+) (((0 + 1) + 2) + 3) []
= ((0 + 1) + 2) + 3        -- ここで初めて計算が始まる
= 6
```

`foldl'` は、次の段に進む前に、アキュムレータを計算してしまう。

```haskell
foldl' (+) 0 [1,2,3]
= foldl' (+) 1 [2,3]       -- 0 + 1 をすぐ計算
= foldl' (+) 3 [3]         -- 1 + 2 をすぐ計算
= foldl' (+) 6 []          -- 3 + 3 をすぐ計算
= 6
```

| | `foldl` | `foldl'` |
|---|---|---|
| アキュムレータ | 計算せずに、式のまま持ち回る | 1 段ごとに値にする |
| 途中で持っているもの | リストの長さだけ入れ子になった式 | 値 1 つ |
| 結果 | 同じ | 同じ |

- 1.4 節のコラムで、遅延評価は「いつ計算するかを処理系が決める」と書いた。たいていは得をするが、ここでは損をしている。全部の要素を使うとわかっている計算を、後回しにする意味がないからである。
- いまの GHC では、スタックの上限がとても大きいので、1 億個でもスタックオーバーフローにならないことが多い。そのかわり、メモリを大量に使う。スタックを 1MB に制限して実行すると、100 万個の `foldl` はスタックオーバーフローになり、`foldl'` は答えを返した（GHC 9.14 で確認）。
- いまの GHC では、`foldl'` は `import Data.List` を書かなくても使える（9.14 で確認）。
- Ruby の `inject` は、ブロックを呼ぶたびに結果を計算するので、`foldl'` と同じ動きである。Ruby には、「あとで計算する」という約束がそもそもない。

</details>

## かっこいい数を見つける

- 各桁の数の合計が 40 になる、最初の自然数を求める。
- まず、各桁の数の合計を求める関数を作る。`show` で数を文字列にし、`Data.Char` の `digitToInt` で、それぞれの文字を数に変える。

```haskell
ghci> digitToInt '2'
2
ghci> digitToInt 'F'
15
```

```haskell
import Data.Char
import Data.List

digitSum :: Int -> Int
digitSum = sum . map digitToInt . show
```

- 次に、条件を満たす最初の要素を探す。`Data.List` の `find` は、述語とリストを受け取り、述語を満たす最初の要素を返す。

```haskell
ghci> :t find
find :: (a -> Bool) -> [a] -> Maybe a
```

### Maybe

- `find` の戻り値の型は、`Maybe a` である。`Maybe a` 型の値は、要素を持たないか、要素を 1 つだけ持つ。
  - 何も持たないことを表す値が、`Nothing` である。
  - `a` 型の値を 1 つ持つことを表すのが、`Just` である。`Just "hey"` の型は `Maybe String` である。
- `find` は、見つかればその要素を `Just` で包んで返し、見つからなければ `Nothing` を返す。

```haskell
ghci> find (> 4) [3,4,5,6,7]
Just 5
ghci> find odd [2,4,6,8,9]
Just 9
ghci> find (=='z') "mjolnir"
Nothing
```

- リスト `[a]` は、要素をいくつでも持てる。`Maybe a` は、0 個か 1 個だけである。失敗するかもしれない計算の結果を表すのに使う。

```haskell
firstTo40 :: Maybe Int
firstTo40 = find (\x -> digitSum x == 40) [1..]
```

```haskell
ghci> firstTo40
Just 49999
```

- 無限リスト `[1..]` から探している。遅延評価なので、最初の 1 つが見つかったところで止まる。
- 合計を 40 に決め打ちせず、引数で受け取るようにすると、もっと汎用的になる。

```haskell
firstTo :: Int -> Maybe Int
firstTo n = find (\x -> digitSum x == n) [1..]
```

```haskell
ghci> firstTo 27
Just 999
ghci> firstTo 13
Just 49
```

<details>
<summary><code>Maybe</code> は、「失敗するかもしれない」を型に書く（原著外の補足）</summary>

1.2 節で、「Haskell には、『何もない』を表す値（Ruby の `nil`）がない」と書いた。`Nothing` は `nil` に似ているが、型がちがう。

| | Ruby の `nil` | Haskell の `Nothing` |
|---|---|---|
| どこに現れるか | どの変数にも入りうる | `Maybe a` 型のところにだけ現れる |
| 型でわかるか | わからない。`find` が `nil` を返すことは、ドキュメントで知る | わかる。戻り値が `Maybe a` と書いてある |
| 確かめ忘れたとき | 実行して `nil` に来たところで `NoMethodError` | コンパイルエラー |

```haskell
ghci> find (> 4) [3,4,5] + 1
（エラー。Maybe a は数ではないので、足せない）
```

- `Just 5` と `5` は、別の型の値である。`Just 5` に `1` を足すことはできない。中身を使うには、`Just` と `Nothing` の両方の場合を書いて、取り出す必要がある。
- だから、「見つからなかった場合」を書き忘れたまま、実行に進むことがない。
- 1.3 節の `head []` は、値を返さずに実行時エラーで止まった。`find` は、同じ「ないかもしれない」を、エラーではなく値で表している。`Maybe` を返すほうが、安全な設計である。

`:t find` を GHCi で見ると、`Foldable t => (a -> Bool) -> t a -> Maybe a` と表示される。5.5 節の `foldl` と同じで、`t a` を `[a]` に読み替えればよい。

</details>

## Ruby との違い

<details>
<summary>Ruby の標準メソッドと、この節の関数（原著外の補足）</summary>

Ruby では、同じ道具がクラスのメソッドとして、はじめから付いている。`import` は要らない。

| Haskell | Ruby |
|---|---|
| `words "wa wa wee"` | `"wa wa wee".split` |
| `sort xs` | `xs.sort` |
| `group xs` | `xs.chunk_while { \|a, b\| a == b }.to_a` |
| `wordNums s` | `s.split.tally` |
| `` "art" `isInfixOf` "party" `` | `"party".include?("art")` |
| `any (> 4) xs` | `xs.any? { \|x\| x > 4 }` |
| `ord 'a'`、`chr 97` | `"a".ord`、`97.chr` |
| `find (> 4) xs` | `xs.find { \|x\| x > 4 }` |
| `digitSum 12345` | `12345.digits.sum` |

```ruby
"wa wa wee wa".split.tally                              # => {"wa"=>3, "wee"=>1}
"hey mark".each_char.map { |c| (c.ord + 3).chr }.join   # => "kh|#pdun"
(1..).find { |x| x.digits.sum == 40 }                   # => 49999
[3, 4, 5].find { |x| x > 9 }                            # => nil
```

- **文字列とリスト。** Haskell の文字列は文字のリストなので（1.3 節）、`isIn` は文字列にも数のリストにも使える。Ruby の `include?` は、文字列では部分文字列を調べ、配列では要素を調べる。配列の「並び」が含まれるかを調べるには、`xs.each_cons(2).include?([1, 2])` のように書く。
- **1 文字の型。** `ord` と `chr` は、Haskell では `Char` と `Int` を行き来する。Ruby には 1 文字の型がないので、1 文字の `String` と `Integer` を行き来する。シーザー暗号で `each_char` と `join` が要るのは、そのためである。
- **見つからないとき。** Ruby の `find` は `nil` を返す。Haskell の `find` は `Nothing` を返し、戻り値の型が `Maybe a` になる。
- **無限に続くもの。** `(1..).find` が止まるのは、`find` が見つけたところで打ち切るメソッドだからである。`select` に替えると終わらない（1.4 節）。

</details>
