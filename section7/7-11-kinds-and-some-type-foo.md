# 7.11 型を司るもの、種類

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.11 節の要約。

## この節の位置づけ

- 型コンストラクタは、ほかの型を引数に取り、最終的に具体型を作る。これは、値を引数に取って値を作る、関数に似ている。型コンストラクタは、関数と同じように部分適用もできる（`Either String` は、型を 1 つ取って `Either String Int` のような具体型を作る）。
- この節では、型が型コンストラクタにどう適用されるかを、きちんと定義する。関数に値がどう適用されるかを、型宣言で定義したのと同じである。
- この節を読まなくても、先に進める。わからなくても、気にしなくてよい。ただ、理解すれば、型システムをとても深く理解できる。

## 種類とは

- `3`、`"YEAH"`、`takeWhile` のような値は（関数も、受け渡しができるので値である）、それぞれ型を持つ。型は、値に付いている小さなラベルで、値について推論するためのものである。
- 型にも、小さなラベルが付いている。それが**種類**（kind）である。種類は、おおよそ「型の型」である。
- GHCi の `:k` コマンドで、型の種類を調べられる。

```haskell
ghci> :k Int
Int :: *
```

- `*` は、その型が具体型であることを表す。具体型とは、型引数を取らない型である。値が持てるのは、具体型だけである。

```haskell
ghci> :k Maybe
Maybe :: * -> *
```

- 型コンストラクタ `Maybe` は、具体型を 1 つ（`Int` など）取り、具体型（`Maybe Int` など）を返す。種類は、それを表している。
- `Int -> Int` が「`Int` を取って `Int` を返す関数」を表すように、`* -> *` は「具体型を 1 つ取って具体型を返す型コンストラクタ」を表す。

```haskell
ghci> :k Maybe Int
Maybe Int :: *
```

- `Maybe` に型引数を適用すると、具体型になった。
- 対応する例として（型と種類は別のものなので、同じではないが）、`:t isUpper` と `:t isUpper 'A'` がある。`isUpper` の型は `Char -> Bool` で、`isUpper 'A'` の型は `Bool` である。ただし、その 2 つの型の種類は、どちらも `*` である。
- `:t` で値の型を調べるように、`:k` で型の種類を調べる。型は値のラベルで、種類は型のラベルである。

```haskell
ghci> :k Either
Either :: * -> * -> *
```

- `Either` は、具体型を 2 つ取って、具体型を作る。2 つの値を取って何かを返す関数の、型宣言に似ている。
- 型コンストラクタは（関数と同じく）カリー化されているので、部分適用できる。

```haskell
ghci> :k Either String
Either String :: * -> *
ghci> :k Either String Int
Either String Int :: *
```

## Functor がほしい種類

- `Either` を `Functor` のインスタンスにするとき、部分適用しなければならなかった（7.10 節）。`Functor` がほしいのは型引数を 1 つだけ取る型で、`Either` は 2 つ取るからである。
- 言いかえると、`Functor` がほしいのは、種類が `* -> *` の型である。`Either` の種類は `* -> * -> *` なので、部分適用して `* -> *` にした。

```haskell
class Functor f where
    fmap :: (a -> b) -> f a -> f b
```

- 型変数 `f` は、「具体型を 1 つ取って、具体型を作る型」として使われている。具体型を作るとわかるのは、関数の中で、値の型として使われているからである。
- そこから、`Functor` のインスタンスになれる型は、種類が `* -> *` でなければならないとわかる。

<details>
<summary>地図: 値、型、種類の 3 段（原著外の補足）</summary>

| | 値の世界 | 型の世界 |
|---|---|---|
| もの | 値（`3`、`Just 'a'`、`isUpper`） | 型（`Int`、`Maybe`、`Either`） |
| ラベル | 型 | 種類 |
| ラベルを調べる | `:t` | `:k` |
| 引数を取らないもの | `True :: Bool` | `Int :: *` |
| 引数を 1 つ取るもの | `not :: Bool -> Bool` | `Maybe :: * -> *` |
| 引数を 2 つ取るもの | `(&&) :: Bool -> Bool -> Bool` | `Either :: * -> * -> *` |
| 部分適用 | `(&&) True :: Bool -> Bool`（5.1 節） | `Either String :: * -> *`（7.6 節） |
| 引数を取るものを、引数に取る | `map :: (a -> b) -> [a] -> [b]`（5.2 節の高階関数） | `Frank :: * -> (* -> *) -> *`（この節の後半） |

この章に出てきた型を、種類で分ける。

| 種類 | 型 | インスタンスにできる型クラス |
|---|---|---|
| `*` | `Int`、`Bool`、`Shape`、`Person`、`TrafficLight`、`Maybe Int`、`[Char]`、`Tree Int`、`Either String Int` | `Eq`、`Ord`、`Show`、`YesNo` |
| `* -> *` | `Maybe`、`[]`、`Tree`、`Vector`、`Either String`、`Map Int` | `Functor` |
| `* -> * -> *` | `Either`、`Map` | （部分適用して `* -> *` にしてから `Functor`） |

- 7.8 節の「`instance Eq Maybe` とは書けない」と、7.10 節の「`instance Functor (Maybe m)` とは書けない」は、同じ規則の表と裏である。型クラスごとに、ほしい種類が決まっている。
- 型クラスにも種類がある。手元の GHC 9.14 では、`:k Eq` は `* -> Constraint`、`:k Functor` は `(* -> *) -> Constraint` だった。「`Eq` は具体型を取り、`Functor` は `* -> *` の型を取る」ことが、そのまま書いてある。
- `*` は、新しい GHC では `Type` とも書く。意味は同じである。

</details>

## 型の練習（type-foo）

### Tofu 型クラス

- 次の、奇妙な型クラスを考える。

```haskell
class Tofu t where
    tofu :: j a -> t a j
```

- この型クラスのインスタンスになれる型の種類を、割り出す。
  - `j a` は、`tofu` が引数に取る値の型として使われている。だから、`j a` の種類は `*` である。
  - `a` を `*` と仮定する。すると、`j` の種類は `* -> *` である。
  - `t` も具体型を作らなければならず、2 つの型を取っている。`a` の種類が `*`、`j` の種類が `* -> *` なので、`t` の種類は `* -> (* -> *) -> *` である。
- つまり `t` は、具体型（`a`）と、具体型を 1 つ取る型コンストラクタ（`j`）を取り、具体型を作る。

### Frank 型

- 種類が `* -> (* -> *) -> *` である型を作る。

```haskell
data Frank a b  = Frank {frankField :: b a} deriving (Show)
```

- 代数データ型のフィールドは値を持つためのものなので、その型の種類は `*` でなければならない。
- `a` を `*` と仮定する。`b` は型引数を 1 つ取っているので、種類は `* -> *` である。
- `a` と `b` は `Frank` の引数なので、`Frank` の種類は `* -> (* -> *) -> *` である。最初の `*` が `a` を、`(* -> *)` が `b` を表す。

```haskell
ghci> :t Frank {frankField = Just "HAHA"}
Frank {frankField = Just "HAHA"} :: Frank [Char] Maybe
ghci> :t Frank {frankField = Node 'a' EmptyTree EmptyTree}
Frank {frankField = Node 'a' EmptyTree EmptyTree} :: Frank Char Tree
ghci> :t Frank {frankField = "YES"}
Frank {frankField = "YES"} :: Frank Char []
```

- `frankField` の型は `b a` という形なので、その値も同じ形の型を持たなければならない。`Just "HAHA"` の型は `Maybe [Char]` で、`['Y','E','S']` の型は `[Char]` である。
- `Frank` の値の型は、`Frank` の種類と合っている。`[Char]` の種類は `*` で、`Maybe` の種類は `* -> *` である。
- `Frank` を `Tofu` のインスタンスにするのは、簡単である。`tofu` は `j a`（たとえば `Maybe Int`）を取り、`t a j` を返す。`t` を `Frank` に、`a` を `Int` に、`j` を `Maybe` に置き換えると、結果の型は `Frank Int Maybe` になる。

```haskell
instance Tofu Frank where
    tofu x = Frank x
```

```haskell
ghci> tofu (Just 'a') :: Frank Char Maybe
Frank {frankField = Just 'a'}
ghci> tofu ["HELLO"] :: Frank [Char] []
Frank {frankField = ["HELLO"]}
```

- あまり役には立たないが、型の練習にはなる。

### Barry 型

```haskell
data Barry t k p = Barry { yabba :: p, dabba :: t k }
```

- これを `Functor` のインスタンスにしたい。`Functor` がほしいのは種類 `* -> *` の型だが、`Barry` はそう見えない。
- `Barry` の種類を割り出す。
  - 型引数を 3 つ取るので、`何か -> 何か -> 何か -> *` という形になる。
  - `p` は具体型なので、種類は `*` である。
  - `k` を `*` と仮定する。すると、`t` の種類は `* -> *` である。
  - 当てはめると、`(* -> *) -> * -> * -> *` になる。

```haskell
ghci> :k Barry
Barry :: (* -> *) -> * -> * -> *
```

- `Functor` のインスタンスにするには、最初の 2 つの型引数を部分適用して、`* -> *` を残す。インスタンス宣言は、`instance Functor (Barry a b) where` で始まる。
- `fmap` を `Barry` 専用の関数として見ると、型は `fmap :: (a -> b) -> Barry c d a -> Barry c d b` になる。`Functor` の `f` を `Barry c d` に置き換えただけである。
- 変わるのは、`Barry` の 3 つ目の型引数である。それは、専用のフィールドに入っている。

```haskell
instance Functor (Barry a b) where
    fmap f (Barry {yabba = x, dabba = y}) = Barry {yabba = f x, dabba = y}
```

- `f` を、1 つ目のフィールドに写しただけである。

## まとめ

- この節では、型引数の働きを見て、それを種類で定式化した。関数の引数を、型宣言で定式化したのと同じである。関数と型コンストラクタには、対応がある。ただし、この 2 つはまったく別のものである。
- 実際に Haskell を書くとき、種類をいじったり、種類を手で推論したりすることは、ふつうない。標準の型クラスのインスタンスを作るときに、自分の型を `* -> *` や `*` に部分適用するくらいである。それでも、それがなぜ、どのように働くのかは、知っておくとよい。
- ここでやったことを全部理解しなくても、先に進める。種類の働きがわかっていれば、Haskell の型システムをしっかりつかめている。

<details>
<summary>種類の推論の手順と、手元の GHC での表示（原著外の補足）</summary>

`Frank` と `Barry` でやったことは、同じ手順である。

1. フィールドの型は、値を持つので、種類 `*` である。
2. フィールドの型が `b a` や `t k` という形なら、後ろ側（`a`、`k`）を `*` と仮定する。すると、前側（`b`、`t`）は `* -> *` である。
3. 型引数の種類を、`data` 宣言に書いた順に並べ、最後に `*` を付ける。

| 型 | フィールド | 型引数の種類 | 型の種類 |
|---|---|---|---|
| `data Frank a b` | `b a` | `a` は `*`、`b` は `* -> *` | `* -> (* -> *) -> *` |
| `data Barry t k p` | `p`、`t k` | `t` は `* -> *`、`k` は `*`、`p` は `*` | `(* -> *) -> * -> * -> *` |

- `Functor` で `fmap` が変えられるのは、最後の型引数だけである。`Barry` では、それが `p` で、`yabba` フィールドだった。7.10 節の `Either a` で、`Right` 側だけを写したのと同じ理由である。
- 5.2 節の `(a -> a) -> a -> a` で、括弧の中が「引数として受け取る関数」だった。`* -> (* -> *) -> *` の括弧も同じで、「引数として受け取る型コンストラクタ」を表す。
- 手元の GHC 9.14 では、原著とちがう表示になるところがあった。

```haskell
ghci> :k Frank
Frank :: k -> (k -> *) -> *
ghci> :k Barry
Barry :: (k -> *) -> k -> * -> *
ghci> :t Frank {frankField = Just "HAHA"}
Frank {frankField = Just "HAHA"} :: Frank String Maybe
```

- 原著が「`a` を `*` と仮定する」と書いているところを、いまの GHC は仮定せず、`k` という変数のままにしている。「`a` の種類は何でもよい。ただし、`b` はその種類のものを受け取ること」という意味である。原著の `*` は、この `k` に `*` を当てはめた場合である。

</details>

## Ruby との違い

<details>
<summary>Ruby には、種類に当たるものがない（原著外の補足）</summary>

種類は、「型引数を取る型」を分類するためのものである。Ruby には型引数がない（7.4 節）ので、分類するものがない。

| | Ruby | Haskell |
|---|---|---|
| 値のラベル | クラス（`3.class` は `Integer`） | 型（`3 :: Int`） |
| ラベルのラベル | クラスのクラスは、どれも `Class`（`Integer.class`、`Array.class`） | 種類。`Int :: *`、`Maybe :: * -> *` と、型ごとにちがう |
| `Array` と「整数の `Array`」の区別 | ない。どちらも `Array` | `[] :: * -> *` と `[Int] :: *` で、種類がちがう |
| ラベルを調べる時点 | 実行時（`obj.class`） | コンパイル時（GHCi では `:t`、`:k`） |

- Ruby で `Integer.class` も `Array.class` も `Class` になるのは、「クラスもオブジェクトである」ことを表している。段を上がっても、同じ仕組み（オブジェクトとクラス）が続く。
- Haskell では、値、型、種類の 3 段は、それぞれ別のものである。ただし、「引数を取る」「部分適用できる」「矢印で書く」という形が、値の段と型の段でそろっている。この章で何度も出てきた「関数と同じように」は、この対応のことである。
- RBS のような型注釈では、`Array[Integer]` と書く。そこでの `Array` は、型を 1 つ受け取るもので、種類 `* -> *` に当たる。ただし、RBS に「種類を引数に取る」書き方（`Functor f` の `f` のように、型コンストラクタそのものを変数にすること）はない。

</details>
