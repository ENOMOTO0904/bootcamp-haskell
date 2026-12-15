# 7.4 型引数

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.4 節の要約。

## 型コンストラクタ

- 値コンストラクタは、値を引数に取り、新しい値を作る。たとえば `Car` は、3 つの値を取り、車の値を作る。
- 同じように、**型コンストラクタ**は、型を引数に取り、新しい型を作る。
- すでに使ってきた `Maybe` の定義で確かめる。

```haskell
data Maybe a = Nothing | Just a
```

- この `a` が**型引数**である。型引数を取るので、`Maybe` は型コンストラクタと呼ばれる。
- `Nothing` でないときに何を持たせたいかによって、`Maybe Int`、`Maybe Car`、`Maybe String` などの型ができる。
- ただの `Maybe` という型の値は、存在しない。`Maybe` は型ではなく、型コンストラクタだからである。値が属せる本物の型になるには、型引数がすべて埋まっていなければならない。
- `Maybe` に `Char` を渡すと、`Maybe Char` という型になる。`Just 'a'` の型は `Maybe Char` である。
- `Maybe` より前から使っていた、型引数を取る型がある。リストである。糖衣構文がかかっているが、リスト型も型引数を取って具体的な型を作る。`[Int]`、`[Char]`、`[[String]]` 型の値はあるが、ただの `[]` 型の値はない。

```haskell
ghci> Just "Haha"
Just "Haha"
ghci> Just 84
Just 84
ghci> :t Just "Haha"
Just "Haha" :: Maybe [Char]
ghci> :t Just 84
Just 84 :: (Num t) => Maybe t
ghci> :t Nothing
Nothing :: Maybe a
ghci> Just 10 :: Maybe Double
Just 10.0
```

- `:t Just "Haha"` では、型推論が `Maybe [Char]` だと割り出している。`Just a` の `a` が文字列なら、`Maybe a` の `a` も文字列だからである。
- `Nothing` の型は `Maybe a` で、多相的である。`Maybe Int` を引数に取る関数に `Nothing` を渡せる。`Nothing` は値を持っていないので、どの型でもかまわないからである。`5` が `Int` としても `Double` としても振る舞えるのと同じである。
- 空リストの型が `[a]` なのも同じである。空リストはどんな型のリストとしても振る舞える。だから、`[1,2,3] ++ []` も `["ha","ha","ha"] ++ []` も書ける。

<details>
<summary>値コンストラクタと型コンストラクタを並べる（原著外の補足）</summary>

`data Maybe a = Nothing | Just a` には、2 種類のコンストラクタが書いてある。`=` の左が型コンストラクタ、右が値コンストラクタである。

| | 値コンストラクタ（`Just`） | 型コンストラクタ（`Maybe`） |
|---|---|---|
| 書いてある場所 | `=` の右 | `=` の左 |
| 受け取るもの | 値（`'a'`） | 型（`Char`） |
| 作るもの | 値（`Just 'a'`） | 型（`Maybe Char`） |
| 使う場所 | 式とパターン | 型宣言（`::` の後ろ）と `data` 宣言 |
| GHCi で調べる | `:t Just` は `a -> Maybe a` | `:k Maybe` は `* -> *`（7.11 節） |

- 2.3 節で、`head :: [a] -> a` の `a` を型変数と呼んだ。`data Maybe a` の `a` も同じ型変数で、こんどは関数の型ではなく、データ型の定義の中で使っている。
- 2.2 節の `[Int]` や 6.3 節の `Map.Map k v` は、型コンストラクタに型を渡した形だった。
- 上の GHCi の出力は、原著のものである。手元の GHC 9.14 では、`Maybe [Char]` は `Maybe String`、`(Num t) => Maybe t` は `Num a => Maybe a` と表示された。意味は同じである。

</details>

## 型引数を使うべきとき

- 型引数は、「中に入っている値の型が何であっても、同じように働くデータ型」に使う。`Maybe a` のように、何かを入れる箱として働く型である。
- `Car` を、型引数を取るように変えることはできる。

```haskell
data Car = Car { company :: String
               , model :: String
               , year :: Int
               } deriving (Show)
```

```haskell
data Car a b c = Car { company :: a
                     , model :: b
                     , year :: c
                     } deriving (Show)
```

- しかし、得るものはおそらくない。結局、`Car String String Int` 型でしか動かない関数を定義することになるからである。
- 最初の定義なら、車の情報を文章にする関数は、次のように書ける。

```haskell
tellCar :: Car -> String
tellCar (Car {company = c, model = m, year = y}) = "This " ++ c ++ " " ++ m ++ " was made in " ++ show y
```

```haskell
ghci> let stang = Car {company="Ford", model="Mustang", year=1967}
ghci> tellCar stang
"This Ford Mustang was made in 1967"
```

- `Car a b c` にすると、型宣言が複雑になる。

```haskell
tellCar :: (Show a) => Car String String a -> String
tellCar (Car {company = c, model = m, year = y}) = "This " ++ c ++ " " ++ m ++ " was made in " ++ show y
```

```haskell
ghci> tellCar (Car "Ford" "Mustang" 1967)
"This Ford Mustang was made in 1967"
ghci> tellCar (Car "Ford" "Mustang" "nineteen sixty seven")
"This Ford Mustang was made in \"nineteen sixty seven\""
```

- 得られるのは、製造年に `Show` のインスタンスなら何でも使えることだけである。実際にはほとんど `Car String String Int` を使うので、型引数にする価値はない。
- リストは、中身の型が何であってもリストとして働く。数のリストを合計したいなら、合計する関数の側で「数のリスト」と指定すればよい。`Maybe` も同じで、「何もない」か「何かが 1 つある」かを表し、その何かの型は問わない。
- `Data.Map` の `Map k v` も、型引数が役に立つ例である。キーの型が `Ord` 型クラスのインスタンスであれば、どんな型からどんな型への対応も作れる。

## データ宣言には型クラス制約を付けない

- マップの型を定義するとき、データ宣言に型クラス制約を付けることもできる。

```haskell
data (Ord k) => Map k v = ...
```

- しかし、Haskell には、**データ宣言には型クラス制約を付けない**という、とても強い習慣がある。得るものが少ないのに、必要のないところにまで制約を書くはめになるからである。
- データ宣言に `Ord k` を付けても付けなくても、「キーに順序がある」ことを使う関数には、制約を書かなければならない。
- データ宣言に付けなければ、キーの順序を使わない関数には、`(Ord k) =>` を書かずに済む。たとえば、マップを連想リストに変える `toList` の型は `toList :: Map k a -> [(k, a)]` である。データ宣言に制約があると、キーを比べない `toList` にも `(Ord k) =>` を書かなければならなくなる。
- つまり、制約はどのみち関数の型宣言に書くことになる。データ宣言には付けない。

<details>
<summary>いまの GHC では、データ宣言の型クラス制約はエラーになる（原著外の補足）</summary>

手元の GHC 9.14 では、原著の書き方はそのままではエラーになった。

```haskell
ghci> data (Ord k) => M k v = M k v
error: [GHC-87429]
    Illegal datatype context: (Ord k) =>
```

`DatatypeContexts` という拡張を有効にすれば書けるが、この機能は非推奨になっている。原著が「習慣として使わない」と書いていたことが、いまは言語の既定になっている。

</details>

## 3 次元ベクトル

- 3 次元ベクトルの型と、その演算を作る。中身はふつう数だが、数の型は何種類もあるので、型引数を使う。

```haskell
data Vector a = Vector a a a deriving (Show)

vplus :: (Num t) => Vector t -> Vector t -> Vector t
(Vector i j k) `vplus` (Vector l m n) = Vector (i+l) (j+m) (k+n)

vectMult :: (Num t) => Vector t -> t -> Vector t
(Vector i j k) `vectMult` m = Vector (i*m) (j*m) (k*m)

scalarMult :: (Num t) => Vector t -> Vector t -> t
(Vector i j k) `scalarMult` (Vector l m n) = i*l + j*m + k*n
```

- `vplus` は、2 つのベクトルを足す。対応する成分どうしを足す。
- `vectMult` は、ベクトルに数（スカラー）を掛ける。
- `scalarMult` は、2 つのベクトルの内積（スカラー積）を求める。
- これらの関数は、`Vector a` の `a` が `Num` 型クラスのインスタンスであれば、`Vector Int` にも `Vector Integer` にも `Vector Float` にも使える。
- 型宣言を見ると、同じ型のベクトルどうしにしか使えないことと、掛ける数もベクトルの中身と同じ型でなければならないことがわかる。
- データ宣言には `Num` の制約を付けていない。付けても、関数の側で同じ制約を繰り返すことになるからである。

```haskell
ghci> Vector 3 5 8 `vplus` Vector 9 2 8
Vector 12 7 16
ghci> Vector 3 5 8 `vplus` Vector 9 2 8 `vplus` Vector 0 2 3
Vector 12 9 19
ghci> Vector 3 9 7 `vectMult` 10
Vector 30 90 70
ghci> Vector 4 9 5 `scalarMult` Vector 9.0 2.0 4.0
74.0
ghci> Vector 2 9 3 `vectMult` (Vector 4 9 5 `scalarMult` Vector 9 2 4)
Vector 148 666 222
```

### 型コンストラクタと値コンストラクタを区別する

- データ宣言で、`=` の前にあるのが型コンストラクタ、後ろにある（`|` で区切られることもある）のが値コンストラクタである。
- `Vector t t t -> Vector t t t -> t` という型宣言は、まちがいである。型宣言には型を書く。型コンストラクタ `Vector` が取る型引数は 1 つである。3 つの引数を取るのは、値コンストラクタのほうである。

<details>
<summary><code>data Vector a = Vector a a a</code> の、2 つの <code>Vector</code>（原著外の補足）</summary>

```
data Vector a = Vector a a a
     ~~~~~~~~   ~~~~~~~~~~~~
     型の世界     値の世界
```

| | 左の `Vector` | 右の `Vector` |
|---|---|---|
| 種類 | 型コンストラクタ | 値コンストラクタ |
| 引数の数 | 1 つ（型 `a`） | 3 つ（`a` 型の値が 3 つ） |
| 使った例 | `Vector t -> Vector t -> Vector t` | `Vector (i+l) (j+m) (k+n)` |

- 右側の `a a a` は、「3 つのフィールドがどれも同じ型 `a` である」という意味である。だから、`Vector 3 'a' True` は型エラーになる。
- 7.2 節の `data Point = Point Float Float` も、型と値コンストラクタが同じ名前だった。型引数が入ると、引数の数がちがうので、区別がより大事になる。

</details>

## Ruby との違い

<details>
<summary>Ruby には型引数がない（原著外の補足）</summary>

Ruby の配列や `Hash` には、何でも入れられる。「中身の型」という情報を、言語は持っていない。

```ruby
[1, "a", nil, [2]].class   # => Array
```

| | Ruby | Haskell |
|---|---|---|
| 配列・リストの型 | どれも `Array` | `[Int]`、`[Char]` など、中身の型ごとにちがう型 |
| 「ないかもしれない値」 | `nil`。どの変数にも入りうる | `Maybe a`。`Maybe Int` と `Int` は別の型 |
| 中身の型を決める | 決めない。実行して、メソッドがなければ `NoMethodError` | 型引数で決める。合わなければコンパイル時に型エラー |
| 中身の型を書く方法 | 型注釈用の RBS なら `Array[Integer]`、`Hash[Symbol, String]` と書ける | 言語そのものの機能 |
| 中身に求める条件 | 書かない。必要なメソッドを持っていれば動く（ダックタイピング） | 関数の型宣言に型クラス制約として書く（`(Num t) =>`） |

- **`Vector` の例を Ruby で書くと、`Vector.new(1, "a", nil)` が作れてしまう。** `vplus` に当たるメソッドを呼んだときに、はじめてエラーになる。Haskell では、`data Vector a = Vector a a a` と書いた時点で、3 つの成分が同じ型であることが決まる。
- **型クラス制約を関数の側に書くのは、ダックタイピングに近い考え方である。** 「`Vector` の中身は数でなければならない」とは決めず、「`vplus` を使うなら、中身は足し算ができなければならない」と、使う場所ごとに条件を書く。Ruby では、その条件が暗黙である。Haskell では、型に書いてある。

</details>
