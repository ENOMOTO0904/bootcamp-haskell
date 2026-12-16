# 7.10 Functor 型クラス

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.10 節の要約。

## Functor とは

- これまで、標準ライブラリの型クラスをいくつも見てきた。順序を付けられるものの `Ord`、等しいかを比べられるものの `Eq`、文字列として表示できるものの `Show`、文字列から値に変換できるものの `Read` である。
- **`Functor`** は、**全体を写せる**（map over できる）もののための型クラスである。リストの `map` が思い浮かぶなら、そのとおりで、リスト型は `Functor` 型クラスに属している。

```haskell
class Functor f where
    fmap :: (a -> b) -> f a -> f b
```

- 関数を 1 つ、`fmap` だけを定義している。既定の実装はない。
- これまでの型クラスの定義では、型クラスの型変数は具体型だった（`(==) :: (Eq a) => a -> a -> Bool` の `a` のように）。ここでの `f` は、具体型ではない。**型引数を 1 つ取る型コンストラクタ**である。
- 復習: `Maybe Int` は具体型だが、`Maybe` は型を 1 つ引数に取る型コンストラクタである。
- `fmap` は、「ある型から別の型への関数」と、「ある型に適用されたファンクター値」を受け取り、「別の型に適用されたファンクター値」を返す。

## リストは Functor である

- `map` の型シグネチャは、`map :: (a -> b) -> [a] -> [b]` である。ある型から別の型への関数と、ある型のリストを受け取り、別の型のリストを返す。
- `map` は、リストにしか使えない `fmap` である。リストは、次のように `Functor` のインスタンスになっている。

```haskell
instance Functor [] where
    fmap = map
```

- `instance Functor [a] where` とは書いていない。`fmap :: (a -> b) -> f a -> f b` から、`f` は型を 1 つ取る型コンストラクタでなければならないとわかるからである。`[a]` はすでに具体型である。`[]` は、型を 1 つ取り、`[Int]`、`[String]`、`[[String]]` などの型を作る型コンストラクタである。

```haskell
ghci> fmap (*2) [1..3]
[2,4,6]
ghci> map (*2) [1..3]
[2,4,6]
```

- 空リストに `map` や `fmap` を使うと、空リストが返る。`[a]` 型の空リストが、`[b]` 型の空リストになる。

## Maybe は Functor である

- 箱のように振る舞える型は、ファンクターになれる。リストは、仕切りが無限にある箱と考えられる。全部が空のことも、1 つだけ埋まっていることも、いくつも埋まっていることもある。
- `Maybe a` も箱のようなものである。何も入っていない（`Nothing`）か、1 つだけ入っている（`Just "HAHA"` など）かである。

```haskell
instance Functor Maybe where
    fmap f (Just x) = Just (f x)
    fmap f Nothing = Nothing
```

- ここでも、`instance Functor (Maybe m) where` ではなく、`instance Functor Maybe where` と書いている。7.9 節の `YesNo` のときとは逆である。`Functor` がほしいのは、具体型ではなく、型を 1 つ取る型コンストラクタだからである。
- 頭の中で `f` を `Maybe` に置き換えると、`fmap` は `(a -> b) -> Maybe a -> Maybe b` になり、問題ない。`f` を `(Maybe m)` に置き換えると、`(a -> b) -> Maybe m a -> Maybe m b` になり、意味をなさない。`Maybe` が取る型引数は 1 つだけだからである。
- 実装は単純である。`Nothing` なら、`Nothing` を返す。空の箱を写しても、空の箱である（空リストを写すと空リストになるのと同じ）。`Just` に入った値なら、中身に関数を適用する。

```haskell
ghci> fmap (++ " HEY GUYS IM INSIDE THE JUST") (Just "Something serious.")
Just "Something serious. HEY GUYS IM INSIDE THE JUST"
ghci> fmap (++ " HEY GUYS IM INSIDE THE JUST") Nothing
Nothing
ghci> fmap (*2) (Just 200)
Just 400
ghci> fmap (*2) Nothing
Nothing
```

## Tree は Functor である

- 7.7 節の `Tree a` も、`Functor` のインスタンスにできる。木は箱とみなせる（値をいくつか持つか、持たない）。型コンストラクタ `Tree` は、型引数をちょうど 1 つ取る。
- `fmap` を `Tree` 専用の関数として見ると、型は `(a -> b) -> Tree a -> Tree b` になる。
- 再帰を使う。空の木を写すと、空の木になる。空でない木を写すと、根の値に関数を適用し、左右の部分木にも同じ関数を写した木になる。

```haskell
instance Functor Tree where
    fmap f EmptyTree = EmptyTree
    fmap f (Node x leftsub rightsub) = Node (f x) (fmap f leftsub) (fmap f rightsub)
```

```haskell
ghci> fmap (*2) EmptyTree
EmptyTree
ghci> fmap (*4) (foldr treeInsert EmptyTree [5,7,3,2,1,7])
Node 28 (Node 4 EmptyTree (Node 8 EmptyTree (Node 12 EmptyTree (Node 20 EmptyTree EmptyTree)))) EmptyTree
```

## Either a は Functor である

- `Functor` がほしいのは、型引数を 1 つだけ取る型コンストラクタである。`Either` は 2 つ取る。
- そこで、`Either` に型引数を 1 つだけ与えて部分適用し、空いている引数を 1 つにする（7.6 節）。標準ライブラリでは、`Either a` が次のようにファンクターになっている。

```haskell
instance Functor (Either a) where
    fmap f (Right x) = Right (f x)
    fmap f (Left x) = Left x
```

- `Either` ではなく、`Either a` をインスタンスにしている。`Either a` は、型引数を 1 つ取る型コンストラクタである。
- `fmap` を `Either a` 専用の関数として見ると、型は `(b -> c) -> Either a b -> Either a c` になる。これは `(b -> c) -> (Either a) b -> (Either a) c` と同じである。
- 実装では、`Right` のときだけ関数を適用し、`Left` のときは何もしない。`Either a b` の定義を見ると、理由がわかる。

```haskell
data Either a b = Left a | Right b
```

- 1 つの関数を両方に適用するには、`a` と `b` が同じ型でなければならない。文字列を受け取って文字列を返す関数を写そうとして、`b` は文字列だが `a` は数だったら、うまくいかない。
- `fmap` の型を見ても、1 つ目の型引数は変わらず、2 つ目だけが変わってよい。1 つ目の型引数に当たるのが、`Left` の中身である。
- 箱のたとえにも合う。`Left` は、「なぜ空なのか」を伝えるエラーメッセージが横に書いてある、空の箱と考えられる。

## Data.Map も Functor にできる

- `Data.Map` のマップも、値を持つ（または持たない）ので、ファンクターにできる。`Map k v` の場合、`fmap` は、`v -> v'` 型の関数を `Map k v` 型のマップに写し、`Map k v'` 型のマップを返す。
- 型の中の `'` には、値に名前を付けるときと同じく、特別な意味はない。「似ているが少しちがうもの」を表すのに使う。
- `Map k` がどのように `Functor` のインスタンスになるかは、自分で考えてみよう、と原著は書いている。

## ファンクター則

- ファンクターは、いくつかの法則に従うべきである。そうすれば、頼りにできる性質を持ち、いちいち考えなくて済む。
- `fmap (+1)` を `[1,2,3,4]` に使えば、結果は `[2,3,4,5]` であって、逆順の `[5,4,3,2]` ではないと期待する。
- `fmap (\a -> a)`（引数をそのまま返す恒等関数）をリストに使えば、同じリストが返ると期待する。
- たとえば、`Tree` 型にまちがったファンクターのインスタンスを与えると、「左の部分木には小さい要素だけ、右の部分木には大きい要素だけ」という木に `fmap` を使った結果が、そうでない木になるかもしれない。
- ファンクター則は、あとの章でくわしく扱う。

<details>
<summary>地図: 4 つのインスタンスを並べる（原著外の補足）</summary>

`fmap :: (a -> b) -> f a -> f b` の `f` に、それぞれの型コンストラクタを当てはめる。

| `f` | `fmap` の型 | 空の場合 | 中身がある場合 |
|---|---|---|---|
| `[]` | `(a -> b) -> [a] -> [b]` | `[]` のまま | すべての要素に関数を適用する |
| `Maybe` | `(a -> b) -> Maybe a -> Maybe b` | `Nothing` のまま | `Just` の中身に適用する |
| `Tree` | `(a -> b) -> Tree a -> Tree b` | `EmptyTree` のまま | すべてのノードの値に適用する |
| `Either e` | `(a -> b) -> Either e a -> Either e b` | `Left` はそのまま | `Right` の中身に適用する |
| `Map k` | `(a -> b) -> Map k a -> Map k b` | 空のマップのまま | すべての値に適用する。キーは変えない |

- **どれも、形は変えずに、中身だけを変えている。** リストの長さ、`Just` か `Nothing` か、木の枝分かれ、`Left` か `Right` か、マップのキーは、`fmap` の前後で同じである。
- 6.3 節の `Map.map` は、`Map` 専用の `fmap` である。型は `Map.map :: (a -> b) -> Map.Map k a -> Map.Map k b` で、上の表の最後の行と同じ形をしている。リストの `map` と `fmap` の関係と同じである。

```haskell
ghci> fmap (++ "!") (Map.fromList [(1,"a"),(2,"b")])
fromList [(1,"a!"),(2,"b!")]
ghci> fmap (*2) (Right 3 :: Either String Int)
Right 6
ghci> fmap (*2) (Left "err" :: Either String Int)
Left "err"
```

`instance` の後ろに書くものを、7.9 節と比べる。

| 型クラス | 型変数に入るもの | `Maybe` の場合 | `Either` の場合 |
|---|---|---|---|
| `Eq`、`YesNo` | 具体型 | `instance YesNo (Maybe a)` | `instance ... (Either a b)` |
| `Functor` | 型引数を 1 つ取る型コンストラクタ | `instance Functor Maybe` | `instance Functor (Either a)` |

- 型引数を、`Eq` や `YesNo` では全部埋め、`Functor` では 1 つ残す。この「いくつ残っているか」を表すのが、7.11 節の種類である。
- `Either` で写せるのが `Right` 側なのは、型引数を左から埋めていくと、最後に残るのが 2 つ目だからである。7.6 節で「成功は `Right`」としていた習慣は、ここで効いている。`fmap` は、成功した値だけを変え、エラーはそのまま通す。

</details>

<details>
<summary><code>Tree</code> の <code>fmap</code> は、二分探索木の性質を守るとはかぎらない（原著外の補足）</summary>

原著の例の `(*4)` は、大小の順番を変えない関数だった。順番を逆にする `negate` を写すと、木の形は同じまま、「左は小さく、右は大きい」という性質が崩れる。

```haskell
ghci> let numsTree = foldr treeInsert EmptyTree [8,6,4,1,7,3,5]
ghci> fmap negate numsTree
Node (-5) (Node (-3) (Node (-1) EmptyTree EmptyTree) (Node (-4) EmptyTree EmptyTree)) (Node (-7) (Node (-6) EmptyTree EmptyTree) (Node (-8) EmptyTree EmptyTree))
ghci> (-8) `treeElem` fmap negate numsTree
False
```

- `-8` は木の中にあるのに、`treeElem` は見つけられない。`-8` は根の `-5` より小さいので左に進むが、`-8` があるのは右である。
- `fmap` は、形を変えずに中身だけを変える。二分探索木では、「中身の大小」と「形」が結び付いているので、中身を自由に変えると食いちがう。
- 7.2 節で、`Data.Map` が値コンストラクタをエクスポートしていない理由を見た。`Map k` の `fmap` が値だけを変えてキーを変えないのも、同じ理由である。キーの順番で木ができているので、キーは勝手に変えさせない。

</details>

## Ruby との違い

<details>
<summary>Ruby の map は、クラスごとに別々のメソッドである（原著外の補足）</summary>

```ruby
[1, 2, 3].map { |x| x * 2 }                        # => [2, 4, 6]
{ a: 1, b: 2 }.transform_values { |x| x * 2 }      # => {:a=>2, :b=>4}
{ a: 1, b: 2 }.map { |k, v| [k, v * 2] }           # => [[:a, 2], [:b, 4]]（Hash ではなく Array になる）
200&.then { |x| x * 2 }                            # => 400
nil&.then { |x| x * 2 }                            # => nil
```

| | Ruby | Haskell |
|---|---|---|
| リスト・配列 | `Array#map` | `fmap`（`map` と同じ） |
| 連想配列・マップ | `Hash#transform_values`。`Hash#map` は `Array` を返す | `fmap`（`Map.map` と同じ） |
| ないかもしれない値 | `&.` と `then`。`nil` なら何もしない | `fmap`。`Nothing` なら何もしない |
| 失敗するかもしれない値 | 例外なので、値として写すことはない | `fmap`。`Left` なら何もしない |
| 自分の型 | `each` を定義して `Enumerable` を `include` すれば、`map` が使える。ただし結果は `Array` | `instance Functor` を書けば、`fmap` が使える。結果は同じ形の型 |
| 共通の名前 | ない。`map`、`transform_values`、`&.` を使い分ける | `fmap` の 1 つ |
| 「写せるもの」を引数に取る | ダックタイピング。`map` というメソッドがあれば動く | `(Functor f) => f a` と、型に書く |

- **`Enumerable#map` は、元の形を保たない。** Ruby の `Hash` や `Set` や `Range` に `map` を使うと、結果はいつも `Array` になる。`Enumerable` は「1 つずつ取り出せる」という約束（`each`）だけでできているので、元の形に組み立て直す方法を知らないからである。Haskell の `fmap` は、型が `f a -> f b` なので、`Tree` を渡せば `Tree` が、`Maybe` を渡せば `Maybe` が返る。
- **`&.` は、`Maybe` の `fmap` に当たる。** `user&.name` は、`user` が `nil` なら `nil` を返し、そうでなければ `name` を呼ぶ。Haskell では `fmap name user` と書く。Ruby では、`nil` のための専用の構文である。Haskell では、リストや木と同じ `fmap` の、`Maybe` 用のインスタンスである。
- **`Functor` は、「型引数を取る型」についての型クラスである。** Ruby には型引数がない（7.4 節）ので、「`Array` というコンテナそのもの」と「`Array[Integer]`」を区別して語る方法が、言語の中にない。`Functor` をそのまま Ruby に写せないのは、このためである。

</details>
