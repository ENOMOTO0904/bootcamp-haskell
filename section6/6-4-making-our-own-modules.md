# 6.4 モジュールを作ってみよう

『すごいHaskellたのしく学ぼう！』第 6 章「モジュール」の 6.4 節の要約。

## モジュールを作る理由

- ほとんどのプログラミング言語は、コードを複数のファイルに分けられる。Haskell も同じである。
- 同じ目的のための関数や型は、1 つのモジュールにまとめるのがよい習慣である。そうしておけば、ほかのプログラムからインポートするだけで再利用できる。

## 幾何学モジュール

- 立体の体積と表面積を求めるモジュールを作る。`Geometry.hs` というファイルを作る。
- モジュールは、関数を**エクスポート**する。モジュールをインポートした側が使えるのは、エクスポートされた関数だけである。モジュールの中だけで使う関数は、外からは見えない。
- ファイルの先頭に、モジュール名と、エクスポートする関数を書く。ファイル名が `Geometry.hs` なら、モジュール名は `Geometry` にする。

```haskell
module Geometry
( sphereVolume
, sphereArea
, cubeVolume
, cubeArea
, cuboidArea
, cuboidVolume
) where

sphereVolume :: Float -> Float
sphereVolume radius = (4.0 / 3.0) * pi * (radius ^ 3)

sphereArea :: Float -> Float
sphereArea radius = 4 * pi * (radius ^ 2)

cubeVolume :: Float -> Float
cubeVolume side = cuboidVolume side side side

cubeArea :: Float -> Float
cubeArea side = cuboidArea side side side

cuboidVolume :: Float -> Float -> Float -> Float
cuboidVolume a b c = rectangleArea a b * c

cuboidArea :: Float -> Float -> Float -> Float
cuboidArea a b c = rectangleArea a b * 2 + rectangleArea a c * 2 + rectangleArea c b * 2

rectangleArea :: Float -> Float -> Float
rectangleArea a b = a * b
```

- 球（sphere）、立方体（cube）、直方体（cuboid）の、体積と表面積を求める。
- 立方体は、すべての辺が同じ長さの直方体である。だから、立方体の関数は、直方体の関数を呼んで定義している。
- `rectangleArea` は、長方形の面積を求める補助関数である。モジュールの中で使っているが、エクスポートはしていない。このモジュールは立体を扱うためのものなので、外に見せる必要がないからである。

### エクスポートしないことの意味

- モジュールを作るときは、ふつう、外から使ってもらう関数（インターフェース）だけをエクスポートし、実装は隠す。
- モジュールを使う人は、エクスポートされていない関数を気にしなくてよい。
- 作る側は、エクスポートしていない関数を、あとで自由に変えたり消したりできる。もともと外から見えていなかったので、だれも困らない。

<details>
<summary>エクスポートリストを省くと、全部が公開される（原著外の補足）</summary>

「書かなかった関数が隠れる」のは、括弧のリストを書いたときだけである。リストを丸ごと省くと、逆にすべての関数がエクスポートされる。

| 書き方 | 外から使える関数 |
|---|---|
| `module Geometry ( cuboidVolume ) where` | `cuboidVolume` だけ |
| `module Geometry where` | すべて。`rectangleArea` も使える |

隠した関数を、インポートした側から呼ぶと、コンパイルエラーになる。

```haskell
import Geometry

main = print (rectangleArea 1 2)
-- エラー。Variable not in scope: rectangleArea
```

- GHCi で `:l Geometry.hs` と直接読み込んだときは、`rectangleArea` も呼べる。モジュールの中に入った状態になるからである。動作確認のための仕組みで、`import Geometry` した別のファイルからは見えない。

</details>

```haskell
import Geometry
```

- モジュールを使うには、こう書く。`Geometry.hs` は、インポートする側のプログラムと同じフォルダに置く。

## 階層的モジュール

- モジュールは、階層構造にできる。モジュールはサブモジュールを持てて、サブモジュールもさらにサブモジュールを持てる。
- `Geometry` を、立体ごとの 3 つのサブモジュールに分ける。`Geometry` というフォルダを作り（先頭は大文字の G）、その中に 3 つのファイルを置く。

```
Geometry/
├── Sphere.hs    -- module Geometry.Sphere
├── Cuboid.hs    -- module Geometry.Cuboid
└── Cube.hs      -- module Geometry.Cube
```

`Sphere.hs`

```haskell
module Geometry.Sphere
( volume
, area
) where

volume :: Float -> Float
volume radius = (4.0 / 3.0) * pi * (radius ^ 3)

area :: Float -> Float
area radius = 4 * pi * (radius ^ 2)
```

`Cuboid.hs`

```haskell
module Geometry.Cuboid
( volume
, area
) where

volume :: Float -> Float -> Float -> Float
volume a b c = rectangleArea a b * c

area :: Float -> Float -> Float -> Float
area a b c = rectangleArea a b * 2 + rectangleArea a c * 2 + rectangleArea c b * 2

rectangleArea :: Float -> Float -> Float
rectangleArea a b = a * b
```

`Cube.hs`

```haskell
module Geometry.Cube
( volume
, area
) where

import qualified Geometry.Cuboid as Cuboid

volume :: Float -> Float
volume side = Cuboid.volume side side side

area :: Float -> Float
area side = Cuboid.area side side side
```

- フォルダ `Geometry` の中の `Sphere.hs` に、`Geometry.Sphere` というモジュール名を付ける。フォルダの階層と、モジュール名の `.` の区切りが対応する。
- 3 つのサブモジュールは、どれも `volume` と `area` という同じ名前の関数を定義している。別々のモジュールなので、同じ名前でかまわない。
- `Geometry.Cube` は、`Geometry.Cuboid` の関数を使いたい。しかし、ふつうにインポートすると、自分の `volume`、`area` と名前がぶつかる。だから、修飾付きでインポートしている（6.1 節）。

### 使う側

- `Geometry` フォルダと同じ階層にあるファイルから、次のようにインポートできる。

```haskell
import Geometry.Sphere
```

- これで `area` と `volume` を呼ぶと、球の表面積と体積が求まる。
- 2 つ以上のサブモジュールを同時に使うときは、名前がぶつかるので、修飾付きでインポートする。

```haskell
import qualified Geometry.Sphere as Sphere
import qualified Geometry.Cuboid as Cuboid
import qualified Geometry.Cube as Cube
```

```haskell
ghci> Sphere.area 1
12.566371
ghci> Cube.volume 2
8.0
ghci> Cuboid.volume 1 2 3
6.0
ghci> Cuboid.rectangleArea 1 2
（エラー。rectangleArea はエクスポートされていないので、使えない）
```

- ファイルが大きくなって関数が増えてきたら、同じ目的の関数を探して、モジュールに切り出せないかを考える。

<details>
<summary>第 6 章のつながり: 6.1 節の道具は、6.4 節で自分が使う側になる（原著外の補足）</summary>

| 6.1 節で見たもの | 6.4 節での使われ方 |
|---|---|
| `import Data.List` で使える関数は、「エクスポートされたもの」だった | `module Geometry ( ... ) where` の括弧の中が、その「エクスポートされたもの」である |
| `Data.List`、`Data.Map` という、`.` で区切った名前 | フォルダ `Data` の中の `List.hs`、`Map.hs` という階層だった |
| `import qualified Data.Map as Map` で `filter` の衝突を避けた | `Geometry.Cube` が、同じ理由で `Geometry.Cuboid` を修飾付きでインポートした |

- 標準ライブラリのモジュールも、自分で作るモジュールも、同じ仕組みでできている。
- 6.3 節の `Map.Map` も、同じ見方ができる。`Data.Map` は、木の作り方を隠して、`fromList`、`lookup`、`insert` といった関数だけをエクスポートしている。使う側は、中身が木であることを知らなくても使える。

</details>

## Ruby との違い

<details>
<summary>Ruby の module / private と、Haskell のモジュール（原著外の補足）</summary>

Ruby で同じものを書くと、次のようになる。

```ruby
# geometry/cuboid.rb
module Geometry
  module Cuboid
    module_function

    def volume(a, b, c) = rectangle_area(a, b) * c

    def rectangle_area(a, b) = a * b
    private_class_method :rectangle_area
  end
end

Geometry::Cuboid.volume(1, 2, 3)        # => 6
Geometry::Cuboid.rectangle_area(1, 2)   # NoMethodError (private method)
```

| | Ruby | Haskell |
|---|---|---|
| まとめる単位 | `module`、`class` | モジュール（1 ファイルに 1 つ） |
| 階層 | `Geometry::Cuboid` | `Geometry.Cuboid` |
| 外に見せるものの決め方 | 何も書かなければ公開。隠すものに `private` を付ける | エクスポートリストに書いたものだけ公開 |
| 隠したものを外から使う | `send` で呼べてしまう | 使えない |
| ファイルとの対応 | 決まりはない。1 ファイルにいくつでも書ける | ファイル名とフォルダが、モジュール名と一致する |
| 同じ名前のモジュールを別の場所で書く | 中身が足される（オープンクラス） | できない |

- **公開の向きが逆である。** Ruby は「隠すもの」に印を付け、Haskell は「見せるもの」を並べる。Haskell では、ファイルの先頭を見れば、そのモジュールが外に何を提供しているかがわかる。
- **ファイルとの対応。** Ruby そのものには決まりがないが、Rails（Zeitwerk）は `geometry/cuboid.rb` に `Geometry::Cuboid` を書く、という規約を置いている。Haskell では、これが規約ではなく言語の決まりである。
- **名前空間と読み込み。** Ruby では、`require` でファイルを読み込むことと、`Geometry::Cuboid` という名前で呼ぶことは、別々の仕組みである。Haskell では、`import Geometry.Cuboid` の 1 行が、両方を兼ねる。
- **状態を持たない。** Ruby の `module` は、定数やインスタンス変数で状態を持てる。Haskell のモジュールは、関数と型の定義をまとめるだけで、書き換えられる状態を持たない。だから、インポートする順番で動きが変わることがない。

</details>
