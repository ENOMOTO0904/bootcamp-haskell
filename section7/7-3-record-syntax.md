# 7.3 レコード構文

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.3 節の要約。

## フィールドに名前がないと困ること

- 人を表すデータ型を作る。持たせたい情報は、名、姓、年齢、身長、電話番号、好きなアイスクリームの味である。

```haskell
data Person = Person String String Int Float String String deriving (Show)
```

```haskell
ghci> let guy = Person "Buddy" "Finklestein" 43 184.2 "526-2928" "Chocolate"
ghci> guy
Person "Buddy" "Finklestein" 43 184.2 "526-2928" "Chocolate"
```

- 動くが、どのフィールドが何なのかが読み取りにくい。
- 情報を 1 つずつ取り出す関数がほしければ、自分で書くことになる。

```haskell
firstName :: Person -> String
firstName (Person firstname _ _ _ _ _) = firstname

lastName :: Person -> String
lastName (Person _ lastname _ _ _ _) = lastname

age :: Person -> Int
age (Person _ _ age _ _ _) = age

height :: Person -> Float
height (Person _ _ _ height _ _) = height

phoneNumber :: Person -> String
phoneNumber (Person _ _ _ _ number _) = number

flavor :: Person -> String
flavor (Person _ _ _ _ _ flavor) = flavor
```

- これも動くが、書くのが面倒である。

## レコード構文

- Haskell には、データ型の別の書き方として**レコード構文**がある。

```haskell
data Person = Person { firstName :: String
                     , lastName :: String
                     , age :: Int
                     , height :: Float
                     , phoneNumber :: String
                     , flavor :: String
                     } deriving (Show)
```

- フィールドの型を空白で区切って並べる代わりに、波括弧を使う。フィールドの名前、`::`、型の順に書く。
- できるデータ型は、前のものとまったく同じである。
- いちばんの利点は、フィールドを取り出す関数が自動で作られることである。この宣言で、`firstName`、`lastName`、`age`、`height`、`phoneNumber`、`flavor` という関数ができる。

```haskell
ghci> :t flavor
flavor :: Person -> String
ghci> :t firstName
firstName :: Person -> String
```

### 表示と作り方も変わる

- レコード構文で定義した型は、`Show` を導出したときの表示が変わる。車を表す型で比べる。メーカー、モデル名、製造年を持つ。

```haskell
data Car = Car String String Int deriving (Show)
```

```haskell
ghci> Car "Ford" "Mustang" 1967
Car "Ford" "Mustang" 1967
```

```haskell
data Car = Car {company :: String, model :: String, year :: Int} deriving (Show)
```

```haskell
ghci> Car {company="Ford", model="Mustang", year=1967}
Car {company = "Ford", model = "Mustang", year = 1967}
```

- レコード構文で値を作るときは、すべてのフィールドを書いてあれば、順番はどうでもよい。レコード構文を使わない場合は、定義の順番どおりに書かなければならない。

### いつ使うか

- 値コンストラクタが複数のフィールドを持ち、どれが何なのかがはっきりしないときに、レコード構文を使う。
- 3 次元ベクトルを `data Vector = Vector Int Int Int` と定義するなら、フィールドがベクトルの成分であることは明らかなので、レコード構文は要らない。`Person` や `Car` では明らかでなかったので、レコード構文が役に立った。

<details>
<summary>レコード構文で定義しても、できるものは同じである（原著外の補足）</summary>

レコード構文は、7.2 節の書き方に、取り出し用の関数と、名前付きの書き方を足したものである。値コンストラクタそのものは変わらない。

```haskell
ghci> Car "Ford" "Mustang" 1967
Car {company = "Ford", model = "Mustang", year = 1967}
ghci> Car {year=1967, company="Ford", model="Mustang"}
Car {company = "Ford", model = "Mustang", year = 1967}
ghci> let stang = Car {company="Ford", model="Mustang", year=1967}
ghci> stang {year = 1968}
Car {company = "Ford", model = "Mustang", year = 1968}
```

- レコード構文で定義した `Car` も、これまでどおり、順番に引数を渡して作れる。
- `stang {year = 1968}` は、一部のフィールドだけを変えた、新しい値を作る書き方である。元の `stang` は変わらない。
- `firstName` や `age` は、`Person -> String` や `Person -> Int` という型の、ふつうの関数である。`map firstName people` のように、5 章の高階関数に渡せる。
- 取り出し用の関数は、モジュールのトップレベルに作られる。だから、同じモジュールで 2 つの型が同じ名前のフィールドを持つと、名前がぶつかる（6.1 節の名前の衝突と同じ問題である）。

</details>

## Ruby との違い

<details>
<summary>Struct や Data.define と、レコード構文（原著外の補足）</summary>

レコード構文は、Ruby の `Struct` や `Data.define`（Ruby 3.2 以降）に近い。どちらも、フィールドに名前を付けると、読み取り用のメソッドが自動で作られる。

```ruby
Person = Data.define(:first_name, :last_name, :age)

guy = Person.new(first_name: "Buddy", last_name: "Finklestein", age: 43)
guy              # => #<data Person first_name="Buddy", last_name="Finklestein", age=43>
guy.first_name   # => "Buddy"
guy.with(age: 44)
# => #<data Person first_name="Buddy", last_name="Finklestein", age=44>

Person.new(first_name: "Buddy")   # ArgumentError: missing keywords: :last_name, :age
Person.new(first_name: 1, last_name: nil, age: "x")
# => #<data Person first_name=1, last_name=nil, age="x">
```

| | Ruby（`Data.define`） | Haskell（レコード構文） |
|---|---|---|
| フィールドの取り出し | メソッド。`guy.first_name` | 関数。`firstName guy` |
| 自分で書く場合 | `attr_reader :first_name` | パターンマッチで取り出す関数 |
| 名前を付けて作る | `Person.new(first_name: ..., ...)`。順番は自由 | `Person {firstName = ..., ...}`。順番は自由 |
| 一部を変えた値を作る | `guy.with(age: 44)` | `guy {age = 44}` |
| フィールドの書き換え | `Data` はできない。`Struct` や `attr_accessor` ならできる | できない |
| フィールドの型 | 決まっていない。何でも入る | 宣言で決まっている。ちがう型は型エラーになる |
| 取り出しの名前の範囲 | そのクラスのメソッド。別のクラスと同じ名前でよい | モジュールの関数。同じモジュールの別の型と同じ名前にはできない |

- **`attr_reader` を手で書いていた時代と同じ流れである。** レコード構文を使わない `firstName (Person firstname _ _ _ _ _) = firstname` は、Ruby で `def first_name; @first_name; end` を全部書くのに当たる。どちらの言語も、その繰り返しを省く書き方を用意している。
- **取り出しが、メソッドではなく関数である。** Ruby の `guy.first_name` は、`guy` というオブジェクトにメッセージを送る。Haskell の `firstName guy` は、`firstName` という関数に `guy` を渡す。`people.map(&:first_name)` に当たるものは、`map firstName people` と書く。

</details>
