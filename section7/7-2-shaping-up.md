# 7.2 形づくる

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.2 節の要約。

## 図形を表す型

- 図形を Haskell で表すことを考える。タプルを使う方法がある。円を `(43.1, 55.0, 10.4)` と書き、1 つ目と 2 つ目を中心の座標、3 つ目を半径とする。
- しかし、このタプルは 3 次元のベクトルにも、ほかの何かにも見える。図形を表す型を自分で作るほうがよい。
- 図形は、円または長方形であるとする。

```haskell
data Shape = Circle Float Float Float | Rectangle Float Float Float Float
```

- 値コンストラクタの後ろに型を書くと、その値コンストラクタが持つ値の型になる。これを**フィールド**という。
- `Circle` は 3 つのフィールドを持つ。最初の 2 つが中心の座標、3 つ目が半径である。
- `Rectangle` は 4 つのフィールドを持つ。最初の 2 つが左上の角の座標、後ろの 2 つが右下の角の座標である。

### 値コンストラクタは関数である

- フィールドは、実は引数である。値コンストラクタは、最終的にそのデータ型の値を返す関数である。

```haskell
ghci> :t Circle
Circle :: Float -> Float -> Float -> Shape
ghci> :t Rectangle
Rectangle :: Float -> Float -> Float -> Float -> Shape
```

### 値コンストラクタでパターンマッチする

- 図形を受け取り、面積を返す関数を作る。

```haskell
surface :: Shape -> Float
surface (Circle _ _ r) = pi * r ^ 2
surface (Rectangle x1 y1 x2 y2) = (abs $ x2 - x1) * (abs $ y2 - y1)
```

- 型宣言は `Shape -> Float` である。`Circle -> Float` とは書けない。`Circle` は型ではなく、型は `Shape` だからである。`True -> Int` という型の関数を書けないのと同じである。
- 値コンストラクタに対して、パターンマッチができる。これまで `[]` や `False` や `5` に対してしていたパターンマッチも、値コンストラクタに対するものだった。それらにはフィールドがなかっただけである。
- 値コンストラクタを書き、フィールドを名前に束縛する。円の面積には半径しか要らないので、座標は `_` で捨てている。

```haskell
ghci> surface $ Circle 10 20 10
314.15927
ghci> surface $ Rectangle 0 0 100 100
10000.0
```

### deriving (Show)

- `Circle 10 20 5` を GHCi にそのまま入力すると、エラーになる。Haskell が、この型の値を文字列で表す方法を知らないからである。GHCi は、値を表示するときに `show` 関数を呼ぶ。
- データ宣言の最後に `deriving (Show)` を付けると、Haskell がその型を自動で `Show` 型クラスのインスタンスにする（くわしくは 7.5 節）。

```haskell
data Shape = Circle Float Float Float | Rectangle Float Float Float Float deriving (Show)
```

```haskell
ghci> Circle 10 20 5
Circle 10.0 20.0 5.0
ghci> Rectangle 50 230 60 90
Rectangle 50.0 230.0 60.0 90.0
```

- 値コンストラクタは関数なので、`map` に渡すことも、部分適用することもできる。中心が同じで半径がちがう円のリストは、次のように作れる。

```haskell
ghci> map (Circle 10 20) [4,5,6,6]
[Circle 10.0 20.0 4.0,Circle 10.0 20.0 5.0,Circle 10.0 20.0 6.0,Circle 10.0 20.0 6.0]
```

<details>
<summary>値コンストラクタは、5 章の道具がそのまま使える関数である（原著外の補足）</summary>

| 式 | 型 | 使っている考え方 |
|---|---|---|
| `Circle` | `Float -> Float -> Float -> Shape` | カリー化された関数（5.1 節） |
| `Circle 10 20` | `Float -> Shape` | 部分適用（5.1 節） |
| `map (Circle 10 20) [4,5,6,6]` | `[Shape]` | 関数を引数に取る関数（5.3 節） |

- ふつうの関数とのちがいは、2 つある。名前が大文字で始まること、パターンに書けることである。
- `surface` は、`Circle` で作った値を `Circle` のパターンで分解している。値コンストラクタは、「値を組み立てる」と「値を分解する」の両方に使う名前である。3.1 節で `x:xs` や `(a, b)` を両方の向きに使ったのと同じである。

</details>

## Point 型で改良する

- 2 次元の点を表すデータ型を作り、図形をわかりやすくする。

```haskell
data Point = Point Float Float deriving (Show)
data Shape = Circle Point Float | Rectangle Point Point deriving (Show)
```

- `Point` では、データ型と値コンストラクタに同じ名前を使っている。特別な意味はないが、値コンストラクタが 1 つだけのときは、型と同じ名前にすることが多い。
- `Circle` は、`Point` 型と `Float` 型の 2 つのフィールドを持つ。どれが何なのかがわかりやすくなった。`Rectangle` も同じである。
- `surface` は、パターンだけを変えればよい。

```haskell
surface :: Shape -> Float
surface (Circle _ r) = pi * r ^ 2
surface (Rectangle (Point x1 y1) (Point x2 y2)) = (abs $ x2 - x1) * (abs $ y2 - y1)
```

- 円のパターンでは、点をまるごと無視している。長方形のパターンでは、入れ子のパターンマッチで点のフィールドを取り出している。点そのものも使いたければ、as パターン（3.1 節）が使える。

```haskell
ghci> surface (Rectangle (Point 0 0) (Point 100 100))
10000.0
ghci> surface (Circle (Point 0 0) 24)
1809.5574
```

### 図形を動かす

- `nudge` は、図形と、x 軸方向と y 軸方向の移動量を受け取り、同じ大きさで位置だけがちがう、新しい図形を返す。

```haskell
nudge :: Shape -> Float -> Float -> Shape
nudge (Circle (Point x y) r) a b = Circle (Point (x+a) (y+b)) r
nudge (Rectangle (Point x1 y1) (Point x2 y2)) a b = Rectangle (Point (x1+a) (y1+b)) (Point (x2+a) (y2+b))
```

```haskell
ghci> nudge (Circle (Point 34 34) 10) 5 10
Circle (Point 39.0 44.0) 10.0
```

- 点を直接扱いたくなければ、原点に決まった大きさの図形を作る補助関数を用意し、それを `nudge` で動かせばよい。

```haskell
baseCircle :: Float -> Shape
baseCircle r = Circle (Point 0 0) r

baseRect :: Float -> Float -> Shape
baseRect width height = Rectangle (Point 0 0) (Point width height)
```

```haskell
ghci> nudge (baseRect 40 100) 60 23
Rectangle (Point 60.0 23.0) (Point 100.0 123.0)
```

## 型をモジュールからエクスポートする

- データ型も、モジュールからエクスポートできる（6.4 節）。型の名前を書き、その後ろの括弧に、エクスポートする値コンストラクタをカンマで区切って書く。すべての値コンストラクタをエクスポートするなら、`..` と書く。

```haskell
module Shapes
( Point(..)
, Shape(..)
, surface
, nudge
, baseCircle
, baseRect
) where
```

- `Shape(..)` は、`Shape` のすべての値コンストラクタをエクスポートする。`Shape (Rectangle, Circle)` と書くのと同じである。インポートした側は、`Rectangle` と `Circle` で図形を作れる。
- `Shape` とだけ書けば、値コンストラクタをエクスポートしないこともできる。その場合、インポートした側は、`baseCircle` と `baseRect` を使ってしか図形を作れない。
- `Data.Map` は、このやり方をしている。値コンストラクタをエクスポートしていないので、`Map.Map [(1,2),(3,4)]` とは書けない。代わりに、`Map.fromList` のような補助関数でマップを作る。
- 値コンストラクタをエクスポートしないと、実装を隠せるので、型がより抽象的になる。モジュールを使う側は、その値コンストラクタでパターンマッチもできなくなる。

<details>
<summary>6 章とのつながり: 値コンストラクタを隠すと、作り方と中身の見方を両方しぼれる（原著外の補足）</summary>

値コンストラクタには、「値を作る」と「パターンマッチで分解する」の 2 つの役割がある。エクスポートしないと、モジュールの外では両方ができなくなる。

| エクスポートの書き方 | 外から値を作る | 外からパターンマッチする |
|---|---|---|
| `Shape(..)` | `Circle`、`Rectangle` で作れる | できる |
| `Shape` | `baseCircle` などの関数を通してだけ作れる | できない |

- 6.4 節の `rectangleArea` は、エクスポートしなかったので、あとで自由に変えられた。型でも同じである。`Data.Map` は中身の木の形を隠しているので、内部の実装を変えても、使う側のコードは壊れない。
- 6.3 節で、マップが `fromList [...]` という形で表示されたのも、値コンストラクタが外に見えていないからである。

</details>

## Ruby との違い

<details>
<summary>クラスの継承と、値コンストラクタの並び（原著外の補足）</summary>

Ruby で「図形は円または長方形」を表すなら、ふつうはクラスを分け、面積の計算をそれぞれのクラスのメソッドにする。Ruby 3.2 以降の `Data.define` とパターンマッチ（`case`/`in`）を使うと、Haskell に近い形でも書ける。

```ruby
Point = Data.define(:x, :y)
Circle = Data.define(:center, :radius)
Rectangle = Data.define(:top_left, :bottom_right)

def surface(shape)
  case shape
  in Circle[_, r]
    Math::PI * r**2
  in Rectangle[Point[x1, y1], Point[x2, y2]]
    (x2 - x1).abs * (y2 - y1).abs
  end
end

surface(Circle.new(Point.new(0, 0), 24))                        # => 1809.5573684677208
surface(Rectangle.new(Point.new(0, 0), Point.new(100, 100)))    # => 10000
surface(Point.new(1, 2))                                        # NoMatchingPatternError
```

| | Ruby | Haskell |
|---|---|---|
| 「円または長方形」 | `Circle` と `Rectangle` は別々のクラス。2 つをまとめる `Shape` は、継承やモジュールで自分で作る | `Shape` という 1 つの型に、値コンストラクタが 2 つある |
| 選択肢の範囲 | 閉じていない。あとから別のクラスを足せる | 閉じている。`data` 宣言に書いたものだけ |
| 面積の計算を書く場所 | ふつうは各クラスのメソッド（`circle.surface`） | 型の外の関数（`surface shape`）。パターンマッチで場合分けする |
| 値を作る | `Circle.new(...)` | `Circle ...`。値コンストラクタは、ふつうの関数として `map` に渡せる |
| フィールドの型 | 何でも入る | `Float` や `Point` と決まっている |
| 想定外のものを渡す | 実行時に `NoMatchingPatternError` | コンパイル時に型エラー |
| 作り方を制限する | `private_class_method :new` | 値コンストラクタをエクスポートしない |

- **場合分けの置き場所がちがう。** Ruby のオブジェクト指向では、図形の種類ごとにクラスを作り、同じ名前のメソッドを持たせる。図形の種類を足すのは楽だが、操作を足すには、すべてのクラスに手を入れる。Haskell では、操作ごとに関数を作り、その中で図形の種類を場合分けする。操作を足すのは楽だが、図形の種類を足すには、すべての関数に手を入れる。
- **`nudge` は元の図形を変えない。** 新しい図形を返す。`Data.define` で作った値も書き換えられないので、同じことは `with` で書く（7.3 節）。

</details>
