# 7.5 インスタンスの自動導出

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.5 節の要約。

## 型クラスの復習

- 2.4 節で学んだとおり、型クラスは、ある振る舞いを定義するインターフェースのようなものである。型は、その振る舞いを備えていれば、型クラスのインスタンスにできる。
- たとえば `Int` 型は、`Eq` 型クラスのインスタンスである。`Eq` は「等しいかどうかを比べられるもの」の振る舞いを定義していて、整数は比べられるからである。`Eq` のインターフェースとして働く関数は、`==` と `/=` である。
- 型クラスは、Java、Python、C++ などのクラスとよく混同される。それらの言語のクラスは、状態を持ち動作をするオブジェクトの設計図である。型クラスは、むしろインターフェースに近い。
- 型クラスからデータを作ることはない。まずデータ型を作り、それが「何として振る舞えるか」を考える。等しいかどうかを比べられるなら `Eq` の、順序を付けられるなら `Ord` のインスタンスにする。
- 型クラスの関数を自分で実装してインスタンスにする方法は、7.8 節で扱う。この節では、Haskell に自動でインスタンスにしてもらう方法を見る。
- データ型を作るときに `deriving` キーワードを使うと、次の型クラスのインスタンスを自動で導出できる: `Eq`、`Ord`、`Enum`、`Bounded`、`Show`、`Read`。

## Eq

```haskell
data Person = Person { firstName :: String
                     , lastName :: String
                     , age :: Int
                     } deriving (Eq)
```

- 名、姓、年齢の組み合わせが同じ人はいないとする。2 人分のレコードが同じ人を表すかどうかを調べることには、意味がある。だから、`Person` を `Eq` のインスタンスにする。
- `Eq` を導出した型の値を `==` や `/=` で比べると、Haskell は、まず値コンストラクタが一致するかを調べる。次に、中のデータがすべて一致するかを、フィールドの組ごとに `==` で調べる。
- 条件が 1 つある。すべてのフィールドの型が、`Eq` のインスタンスでなければならない。`String` も `Int` もそうなので、問題ない。

```haskell
ghci> let mikeD = Person {firstName = "Michael", lastName = "Diamond", age = 43}
ghci> let adRock = Person {firstName = "Adam", lastName = "Horovitz", age = 41}
ghci> let mca = Person {firstName = "Adam", lastName = "Yauch", age = 44}
ghci> mca == adRock
False
ghci> mikeD == adRock
False
ghci> mikeD == mikeD
True
ghci> mikeD == Person {firstName = "Michael", lastName = "Diamond", age = 43}
True
```

- `Person` が `Eq` のインスタンスになったので、型シグネチャに `Eq a` という型クラス制約を持つ関数の `a` として使える。たとえば `elem` である。

```haskell
ghci> let beastieBoys = [mca, adRock, mikeD]
ghci> mikeD `elem` beastieBoys
True
```

## Show と Read

- `Show` は文字列に変換できるもの、`Read` は文字列から変換できるもののための型クラスである。`Eq` と同じく、フィールドの型も `Show` や `Read` のインスタンスでなければならない。

```haskell
data Person = Person { firstName :: String
                     , lastName :: String
                     , age :: Int
                     } deriving (Eq, Show, Read)
```

```haskell
ghci> let mikeD = Person {firstName = "Michael", lastName = "Diamond", age = 43}
ghci> mikeD
Person {firstName = "Michael", lastName = "Diamond", age = 43}
ghci> "mikeD is: " ++ show mikeD
"mikeD is: Person {firstName = \"Michael\", lastName = \"Diamond\", age = 43}"
```

- `Read` は、`Show` のほぼ逆である。`read` を使うときは、結果の型を型注釈で伝えなければならない（2.4 節）。

```haskell
ghci> read "Person {firstName =\"Michael\", lastName =\"Diamond\", age = 43}" :: Person
Person {firstName = "Michael", lastName = "Diamond", age = 43}
```

- `read` の結果を、型を推論できる形であとで使うなら、型注釈は要らない。

```haskell
ghci> read "Person {firstName =\"Michael\", lastName =\"Diamond\", age = 43}" == mikeD
True
```

- 型引数を取る型も `read` できるが、型引数を埋めなければならない。`read "Just 't'" :: Maybe a` はできないが、`read "Just 't'" :: Maybe Char` はできる。

## Ord

- `Ord` は、順序を付けられる値を持つ型のための型クラスである。
- 同じ型の、ちがう値コンストラクタで作られた 2 つの値を比べると、**先に定義されている値コンストラクタで作られた値のほうが小さい**とみなされる。
- `Bool` で考える。比較の振る舞いを見るために、次のように定義されていると考える。

```haskell
data Bool = False | True deriving (Ord)
```

- `False` が先、`True` が後なので、`True` は `False` より大きい。

```haskell
ghci> True `compare` False
GT
ghci> True > False
True
ghci> True < False
False
```

- `Maybe a` では、`Nothing` が `Just` より前に書かれている。だから `Nothing` は、どんな `Just` の値よりも小さい。2 つの `Just` の値を比べるときは、中身を比べる。

```haskell
ghci> Nothing < Just 100
True
ghci> Nothing > Just (-49999)
False
ghci> Just 3 `compare` Just 2
GT
ghci> Just 100 > Just 50
True
```

- `Just (*3) > Just (*2)` のような比較はできない。`(*3)` や `(*2)` は関数で、関数は `Ord` のインスタンスではないからである。

## Enum と Bounded

- 代数データ型で、列挙型を簡単に作れる。`Enum` と `Bounded` が役に立つ。

```haskell
data Day = Monday | Tuesday | Wednesday | Thursday | Friday | Saturday | Sunday
           deriving (Eq, Ord, Show, Read, Bounded, Enum)
```

- すべての値コンストラクタが引数（フィールド）を取らないので、`Enum` のインスタンスにできる。`Enum` は、前の値と後ろの値があるもののための型クラスである。
- `Bounded` は、最小値と最大値があるもののための型クラスである。
- `Show` と `Read` のインスタンスなので、文字列との変換ができる。

```haskell
ghci> Wednesday
Wednesday
ghci> show Wednesday
"Wednesday"
ghci> read "Saturday" :: Day
Saturday
```

- `Eq` と `Ord` のインスタンスなので、比べられる。

```haskell
ghci> Saturday == Sunday
False
ghci> Saturday == Saturday
True
ghci> Saturday > Friday
True
ghci> Monday `compare` Wednesday
LT
```

- `Bounded` のインスタンスなので、最初の日と最後の日がわかる。

```haskell
ghci> minBound :: Day
Monday
ghci> maxBound :: Day
Sunday
```

- `Enum` のインスタンスなので、前の日と次の日がわかり、レンジ（1.4 節）も作れる。

```haskell
ghci> succ Monday
Tuesday
ghci> pred Saturday
Friday
ghci> [Thursday .. Sunday]
[Thursday,Friday,Saturday,Sunday]
ghci> [minBound .. maxBound] :: [Day]
[Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday]
```

<details>
<summary>2.4 節の型クラスの表を、「使う側」から「作る側」へ（原著外の補足）</summary>

2.4 節では、これらの型クラスを「すでにある型が何をできるか」として学んだ。この節では、同じ型クラスを、自分の型に付けている。

| 型クラス | 使えるようになる関数 | 自動導出でのふるまい | 導出の条件 |
|---|---|---|---|
| `Eq` | `==`、`/=` | 値コンストラクタが同じで、フィールドがすべて等しければ等しい | フィールドの型がすべて `Eq` |
| `Ord` | `<`、`>`、`compare` など | 先に書いた値コンストラクタほど小さい。同じなら、フィールドを順に比べる | フィールドの型がすべて `Ord` |
| `Show` | `show` | コードに書くときと同じ形の文字列にする | フィールドの型がすべて `Show` |
| `Read` | `read` | `show` の形の文字列から値に戻す | フィールドの型がすべて `Read` |
| `Enum` | `succ`、`pred`、レンジ | 書いた順に並べる | すべての値コンストラクタがフィールドを持たない |
| `Bounded` | `minBound`、`maxBound` | 最初と最後の値コンストラクタ | すべての値コンストラクタがフィールドを持たない、など |

- **値コンストラクタを書く順番に、意味がある。** `data Day = Monday | Tuesday | ...` の並び順が、そのまま大小と前後の順番になる。
- **型クラス制約を満たす型を、自分で増やせる。** `elem :: (Eq a) => a -> [a] -> Bool` は、`Person` という型を知らない。それでも、`Person` が `Eq` のインスタンスになったので使える。6.3 節の `Data.Map` のキーも、`Ord` を導出した型なら自分の型を使える。
- `succ Sunday` は、次の値がないので実行時エラーになる（手元の GHC 9.14 で確かめた）。型では防げない。

</details>

## Ruby との違い

<details>
<summary>Ruby では、同じことを別々の仕組みでやっている（原著外の補足）</summary>

```ruby
Person = Data.define(:first_name, :last_name, :age)

a = Person.new(first_name: "Michael", last_name: "Diamond", age: 43)
b = Person.new(first_name: "Michael", last_name: "Diamond", age: 43)

a == b            # => true（フィールドを比べる）
a.equal?(b)       # => false（別のオブジェクト）
[a].include?(b)   # => true
a                 # => #<data Person first_name="Michael", last_name="Diamond", age=43>
a < b             # NoMethodError

class Plain
  def initialize(n) = @n = n
end
Plain.new(1) == Plain.new(1)   # => false（同じオブジェクトかどうかを比べる）
```

| Haskell の型クラス | Ruby で当たるもの | ちがい |
|---|---|---|
| `Eq` | `==` メソッド | Ruby では、すべてのオブジェクトが `==` を持つ。既定は「同じオブジェクトか」。`Struct` と `Data` は、フィールドを比べる `==` を用意してくれる |
| `Ord` | `<=>` メソッドと `Comparable` | 自動では付かない。自分で `<=>` を書く（7.8 節） |
| `Show` | `inspect`、`to_s` | すべてのオブジェクトが持つ。既定は `#<Plain:0x000...>` のような表示 |
| `Read` | 決まったものはない | `inspect` の文字列から元の値に戻す、共通の方法はない |
| `Enum` | `succ` メソッド | `Integer` や `String` は `succ` を持ち、`Range` にできる。自分のクラスには自分で書く |
| `Bounded` | 決まったものはない | 定数（`MIN`、`MAX`）を自分で置く |

- **既定のちがい。** Ruby では、どんなオブジェクトも `==` と `inspect` を持っている。ただし、既定の `==` はフィールドを比べない。Haskell では、`deriving` を書かなければ `==` も `show` も使えない。書けば、フィールドを比べる `==` になる。「使えるが、思ったとおりに働くとはかぎらない」のが Ruby、「頼まなければ使えないが、頼んだものは型で保証される」のが Haskell である。
- **列挙型。** Ruby には、`data Day = Monday | ...` に当たる列挙の構文がない。シンボルの配列で代用することが多い。

```ruby
DAYS = %i[monday tuesday wednesday thursday friday saturday sunday].freeze

DAYS.first                       # => :monday
DAYS[DAYS.index(:monday) + 1]    # => :tuesday
DAYS[DAYS.index(:thursday)..]    # => [:thursday, :friday, :saturday, :sunday]
:saturday > :friday              # => true（アルファベット順での比較）
```

- シンボルの `>` は、名前のアルファベット順で比べる。`:saturday > :friday` が `true` になるのは、たまたまである（`:monday > :friday` も `true` になる）。配列での位置という「順番」は、`index` を使って自分で扱う。Haskell の `Day` は、定義の順番が、そのまま `>` や `succ` やレンジの順番になる。

</details>
