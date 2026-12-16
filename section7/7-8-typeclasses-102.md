# 7.8 型クラス 中級講座

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.8 節の要約。

## この節で扱うこと

- これまで、標準の型クラスと、それに属する型を見てきた（2.4 節）。自分の型を、自動導出で標準の型クラスのインスタンスにする方法も学んだ（7.5 節）。
- この節では、型クラスを自分で作る方法と、型を手でインスタンスにする方法を学ぶ。
- 復習: 型クラスはインターフェースのようなものである。型クラスは、ある振る舞い（等しいかの比較、順序の比較、列挙など）を定義する。その振る舞いができる型を、型クラスのインスタンスにする。
- 型クラスの振る舞いは、関数を定義するか、型宣言だけを書いておいてあとで実装することで実現する。「ある型が型クラスのインスタンスである」とは、その型クラスが定義する関数を、その型で使えるという意味である。
- 型クラスは、Java や Python のクラスとは、ほとんど関係がない。

## Eq 型クラスの定義

- 標準ライブラリで、`Eq` は次のように定義されている。

```haskell
class Eq a where
    (==) :: a -> a -> Bool
    (/=) :: a -> a -> Bool
    x == y = not (x /= y)
    x /= y = not (x == y)
```

- `class Eq a where` は、`Eq` という名前の新しい型クラスを定義する、という意味である。
- `a` は型変数で、あとで `Eq` のインスタンスになる型の役をする。`a` という名前でなくてもよく、1 文字でなくてもよい。小文字で始まる単語であればよい。
- 続けて、関数をいくつか定義する。関数の本体は、実装しなくてもよい。型宣言だけは書かなければならない。
- `class Eq equatable where` と書き、`(==) :: equatable -> equatable -> Bool` と型宣言したほうが、わかりやすいかもしれない。
- `Eq` では、関数の本体も実装してある。ただし、**相互再帰**で定義している。「`Eq` の 2 つの値は、ちがっていなければ等しい。等しくなければ、ちがっている」と言っている。なぜこうするのかは、すぐあとでわかる。
- `class Eq a where` の中で `(==) :: a -> a -> Bool` と型宣言すると、その関数の型をあとで調べたときには、`(Eq a) => a -> a -> Bool` になっている。

## 手でインスタンスにする

- 型クラスは、それだけではあまり役に立たない。型をそのインスタンスにして、はじめて便利になる。

```haskell
data TrafficLight = Red | Yellow | Green
```

- 信号機の状態を表す型である。インスタンスを導出していない。`Eq` や `Show` は導出できるが、ここでは手で書く。

```haskell
instance Eq TrafficLight where
    Red == Red = True
    Green == Green = True
    Yellow == Yellow = True
    _ == _ = False
```

- `class` は新しい型クラスを定義するためのもので、`instance` は型を型クラスのインスタンスにするためのものである。
- `Eq` を定義したときは `class Eq a where` と書き、`a` があとでインスタンスになる型の役をした。インスタンスを作るときは `instance Eq TrafficLight where` と書く。`a` を実際の型に置き換えている。
- `==` はパターンマッチで実装している。2 つの信号が等しくない場合のほうがずっと多いので、等しい場合だけを書き、それ以外はすべて等しくないとする、何にでも合うパターンを最後に置いている。

### 最小完全定義

- クラス宣言で、`==` は `/=` を使って、`/=` は `==` を使って定義されていた。だから、インスタンス宣言では、どちらか一方を上書きするだけでよい。
- これを、型クラスの**最小完全定義**という。型が、型クラスの示すとおりに振る舞うために、最低限実装しなければならない関数のことである。`Eq` の最小完全定義は、`==` と `/=` のどちらか一方である。
- もし `Eq` が次のように定義されていたら、インスタンスにするときに、両方の関数を実装しなければならない。Haskell には、2 つの関数の関係がわからないからである。

```haskell
class Eq a where
    (==) :: a -> a -> Bool
    (/=) :: a -> a -> Bool
```

### Show のインスタンス

- `Show` の最小完全定義は、値を受け取って文字列にする `show` 関数だけである。

```haskell
instance Show TrafficLight where
    show Red = "Red light"
    show Yellow = "Yellow light"
    show Green = "Green light"
```

```haskell
ghci> Red == Red
True
ghci> Red == Yellow
False
ghci> Red `elem` [Red, Yellow, Green]
True
ghci> [Red, Yellow, Green]
[Red light,Yellow light,Green light]
```

- `Eq` は、導出しても同じ結果になった。`Show` を導出すると、値コンストラクタがそのまま文字列になるだけである。`"Red light"` のように表示したければ、インスタンス宣言を手で書く。

<details>
<summary><code>class</code>、<code>instance</code>、<code>deriving</code> の関係（原著外の補足）</summary>

| 書くもの | すること | 例 |
|---|---|---|
| `class Eq a where ...` | 型クラスを作る。「どんな関数が使えるか」を型宣言で決める | `(==) :: a -> a -> Bool` |
| `data TrafficLight = ...` | 型を作る | 7.1 節 |
| `instance Eq TrafficLight where ...` | 型を、型クラスのインスタンスにする。関数の中身を、その型用に書く | `Red == Red = True` |
| `deriving (Eq)` | `instance` 宣言を、Haskell に自動で書いてもらう | 7.5 節 |

- 型と型クラスは、別々に定義する。その 2 つを結び付けるのが、`instance` である。だから、すでにある型を、あとから作った型クラスのインスタンスにできる（7.9 節で `Int` や `Bool` にそうする）。
- 手元の GHC 9.14 で `:info Eq` を見ると、最小完全定義が `{-# MINIMAL (==) | (/=) #-}` と書かれていた。「`==` または `/=`」という意味である。
- `Red /= Yellow` は、書いていないのに `True` を返す。クラス宣言の既定の実装 `x /= y = not (x == y)` が使われるからである。
- どちらも実装しないと、`==` が `/=` を呼び、`/=` が `==` を呼んで、止まらなくなる。相互再帰には、基底部がない。

</details>

## サブクラス

- 型クラスを、別の型クラスのサブクラスにすることもできる。`Num` のクラス宣言の最初の部分は、次のとおりである。

```haskell
class (Eq a) => Num a where
   ...
```

- `class Num a where` と書くのと同じだが、「型 `a` は `Eq` のインスタンスでなければならない」という条件が付いている。つまり、ある型を `Num` のインスタンスにする前に、`Eq` のインスタンスにしなければならない。
- ある型を数とみなす前に、その型の値が等しいかどうかを比べられることを求めるのは、もっともである。
- サブクラス化とは、これだけのことである。クラス宣言に付けた型クラス制約にすぎない。
- クラス宣言やインスタンス宣言の中で関数の本体を書くときは、`a` が `Eq` のインスタンスだと仮定できるので、その型の値に `==` を使える。

## 型コンストラクタをインスタンスにする

- `Maybe` やリストは、どうやって型クラスのインスタンスになっているのか。`Maybe` が `TrafficLight` とちがうのは、それ自体は具体型ではなく、型引数を 1 つ取って具体型（`Maybe Char` など）を作る型コンストラクタであることである。

```haskell
class Eq a where
    (==) :: a -> a -> Bool
    (/=) :: a -> a -> Bool
    x == y = not (x /= y)
    x /= y = not (x == y)
```

- 型宣言から、`a` は具体型として使われているとわかる。関数の型に出てくる型は、すべて具体型でなければならないからである（`a -> Maybe` という型の関数はないが、`a -> Maybe a` や `Maybe Int -> Maybe String` という型の関数はある）。
- だから、次のようには書けない。

```haskell
instance Eq Maybe where
    ...
```

- かといって、`instance Eq (Maybe Int) where`、`instance Eq (Maybe Char) where` と、すべての型について書くのは大変である。そこで、次のように書く。

```haskell
instance Eq (Maybe m) where
    Just x == Just y = x == y
    Nothing == Nothing = True
    _ == _ = False
```

- 「`Maybe 何か` という形の型を、すべて `Eq` のインスタンスにする」という意味である。`(Maybe m)` が、`class Eq a where` の `a` の役をしている。`Maybe` は具体型ではないが、`Maybe m` は具体型である。
- ただし、これには問題が 1 つある。`Maybe` の中身に `==` を使っているが、中身が `Eq` のインスタンスである保証がない。そこで、インスタンス宣言に型クラス制約を付ける。

```haskell
instance (Eq m) => Eq (Maybe m) where
    Just x == Just y = x == y
    Nothing == Nothing = True
    _ == _ = False
```

- 「`Maybe m` という形の型を `Eq` のインスタンスにする。ただし、`m`（`Maybe` の中身）も `Eq` のインスタンスである型だけ」という意味である。Haskell が自動で導出するインスタンスも、これと同じである。

### 型クラス制約の 2 つの使い道

- **クラス宣言**の型クラス制約は、ほとんどの場合、型クラスを別の型クラスのサブクラスにするために使う。
- **インスタンス宣言**の型クラス制約は、型の中身についての条件を表すために使う。上の例では、`Maybe` の中身も `Eq` のインスタンスであることを求めた。

### インスタンスを作るときの考え方

- 型宣言の中で、型が具体型として使われているなら（`a -> a -> Bool` の `a` のように）、型引数を与えて括弧で囲み、具体型にしなければならない。
- インスタンスにする型は、クラス宣言の型変数を置き換える。頭の中で、関数の型宣言に自分の型を当てはめてみるとよい。`(==) :: Maybe -> Maybe -> Bool` は意味をなさないが、`(==) :: (Eq m) => Maybe m -> Maybe m -> Bool` は意味をなす。

### :info

- ある型クラスのインスタンスを知りたいときは、GHCi で `:info YourTypeClass` と入力する。`:info Num` は、型クラスが定義する関数と、その型クラスに属する型の一覧を表示する。
- `:info` は、型や型コンストラクタにも使える。`:info Maybe` は、`Maybe` がインスタンスになっている型クラスをすべて表示する。関数の型宣言も表示できる。

<details>
<summary>型クラス制約を書ける場所の一覧（原著外の補足）</summary>

| 書く場所 | 例 | 意味 | 学んだ節 |
|---|---|---|---|
| 関数の型宣言 | `elem :: (Eq a) => a -> [a] -> Bool` | この関数を使えるのは、`a` が `Eq` の型のときだけ | 2.4 節 |
| クラス宣言 | `class (Eq a) => Num a where` | `Num` のインスタンスにできるのは、`Eq` のインスタンスである型だけ（サブクラス） | この節 |
| インスタンス宣言 | `instance (Eq m) => Eq (Maybe m) where` | `Maybe m` が `Eq` なのは、中身の `m` が `Eq` のときだけ | この節 |
| データ宣言 | `data (Ord k) => Map k v = ...` | 書かない | 7.4 節 |

- 7.5 節で、「`Eq` を導出するには、フィールドの型がすべて `Eq` でなければならない」と学んだ。インスタンス宣言の `(Eq m) =>` が、その条件を書いたものである。`Just (*3) == Just (*2)` ができないのは、関数が `Eq` のインスタンスではなく、この制約を満たさないからである。
- `instance Eq Maybe where` と書くと、手元の GHC 9.14 では「`Maybe` の種類は `* -> *` だが、型が必要である」という内容のエラーになった。この「種類」が、7.11 節の話題である。

</details>

## Ruby との違い

<details>
<summary>型クラスにいちばん近いのは、Comparable のようなモジュールである（原著外の補足）</summary>

`==` と `to_s` を手で書くところは、Ruby でもほぼ同じ形になる。

```ruby
class TrafficLight
  attr_reader :color
  def initialize(color) = @color = color

  def ==(other) = other.is_a?(TrafficLight) && color == other.color
  def to_s = "#{color.capitalize} light"
  def inspect = to_s
end

red = TrafficLight.new(:red)
red == TrafficLight.new(:red)               # => true
red != TrafficLight.new(:yellow)            # => true（!= は == から自動で決まる）
[red].include?(TrafficLight.new(:red))      # => true
[red, TrafficLight.new(:green)]             # => [Red light, Green light]
```

「いくつかのメソッドを実装すれば、残りが手に入る」という、最小完全定義と同じ仕組みが、`Comparable` と `Enumerable` にある。

```ruby
class Version
  include Comparable
  attr_reader :n
  def initialize(n) = @n = n
  def <=>(other) = n <=> other.n
end

Version.new(1) < Version.new(2)                                # => true
Version.new(2) == Version.new(2)                               # => true
Version.new(3).between?(Version.new(1), Version.new(5))        # => true

class NoCmp
  include Comparable
end
NoCmp.new < NoCmp.new   # ArgumentError: comparison of NoCmp with NoCmp failed
```

| | Ruby | Haskell |
|---|---|---|
| 振る舞いの定義 | モジュール（`Comparable`、`Enumerable`） | 型クラス（`class Eq a where`） |
| 型に振る舞いを持たせる | クラスの中で `include Comparable` と書き、`<=>` を定義する | `instance Eq TrafficLight where` と書き、`==` を定義する |
| 最小限の実装 | `Comparable` には `<=>`、`Enumerable` には `each` | `Eq` には `==` か `/=`、`Show` には `show` |
| 実装を忘れると | 呼んだときに実行時エラー | コンパイル時に警告が出る |
| 既存の型にあとから足す | クラスを開き直して足す（オープンクラス）。全体に影響する | 別の場所に `instance` 宣言を書ける。型の定義は触らない |
| 振る舞いを求める | 書かない。メソッドを呼べれば動く（ダックタイピング） | 型クラス制約 `(Eq a) =>` として型に書く |
| サブクラス | クラスの継承（`class Dog < Animal`）。実装を引き継ぐ | `class (Eq a) => Num a`。「先にこの型クラスのインスタンスであること」という条件 |
| 中身への条件 | 書かない。`[1, 2] == [1, 2]` は、中身の `==` を実行時に呼ぶ | `instance (Eq m) => Eq (Maybe m)` と、型で書く |

- **「サブクラス」という言葉に注意する。** Ruby の継承は、親クラスのメソッドとデータの持ち方を引き継ぐ。Haskell の型クラスのサブクラスは、何も引き継がない。「`Num` のインスタンスになるには、`Eq` のインスタンスでもあること」という前提条件である。Ruby で言えば、「`Comparable` を `include` するなら `<=>` を定義しておくこと」という約束に近い。
- **`!=` が自動で決まるところは同じである。** Ruby の `!=` は、定義しなければ `==` の否定になる。Haskell の `/=` の既定の実装 `x /= y = not (x == y)` と同じ考え方である。
- **型がメソッドを持つのではない。** Ruby の `==` は、左のオブジェクトのメソッドである（`a.==(b)`）。Haskell の `==` は、型クラスに属する関数で、引数の型に応じて、どのインスタンスの実装を使うかが決まる。この選択は、実行時ではなく、型を見てコンパイル時に行われる。

</details>
