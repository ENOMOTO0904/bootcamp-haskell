# 7.6 型シノニム

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.6 節の要約。

## 型に別名を付ける

- `[Char]` と `String` は同じ型で、どちらを書いてもよい（2.1 節）。これは**型シノニム**（型の別名）で実現されている。
- 型シノニムは、それ自体は何もしない。ある型に別の名前を付けて、コードやドキュメントを読む人にわかりやすくするだけである。
- 標準ライブラリは、`String` を `[Char]` の別名として次のように定義している。

```haskell
type String = [Char]
```

- `type` キーワードは誤解を招きやすい。新しいものは何も作っていない（それは `data` の仕事である）。すでにある型に、別名を付けているだけである。
- `toUpperString :: [Char] -> [Char]` と `toUpperString :: String -> String` は同じ意味で、後者のほうが読みやすい。

### 電話帳の例

- 6.3 節で、電話帳を連想リストで表した。

```haskell
phoneBook :: [(String,String)]
phoneBook =
    [("betty","555-2938")
    ,("bonnie","452-2928")
    ,("patsy","493-2928")
    ,("lucille","205-2928")
    ,("wendy","939-8282")
    ,("penny","853-2492")
    ]
```

- `[(String,String)]` という型からは、「文字列から文字列への連想リスト」ということしかわからない。型シノニムで、型宣言にもっと情報を持たせる。

```haskell
type PhoneNumber = String
type Name = String
type PhoneBook = [(Name,PhoneNumber)]
```

- `String` に別名を付けるのは、関数の中でその文字列が何として使われ、何を表すのかを伝えたいときに、Haskell プログラマがよくやることである。
- 名前と番号の組が電話帳にあるかを調べる関数に、わかりやすい型宣言を付けられる。

```haskell
inPhoneBook :: Name -> PhoneNumber -> PhoneBook -> Bool
inPhoneBook name pnumber pbook = (name,pnumber) `elem` pbook
```

- 型シノニムを使わなければ、型は `String -> String -> [(String,String)] -> Bool` になる。
- ただし、使いすぎてはいけない。型シノニムを使うのは、次のどちらかのときである。
  - すでにある型が、関数の中で何を表しているかを示したいとき（型宣言がよいドキュメントになる）。
  - 長めの型（`[(String,String)]` など）が何度も出てきて、それが文脈の中で特定の何かを表しているとき。

## 型シノニムの型引数

- 型シノニムも、型引数を取れる。連想リストを表しつつ、キーと値にどんな型でも使えるようにするには、次のように書く。

```haskell
type AssocList k v = [(k,v)]
```

- 連想リストからキーで値を取り出す関数の型は、`(Eq k) => k -> AssocList k v -> Maybe v` と書ける。
- `AssocList` は、2 つの型を取って具体型を作る型コンストラクタである。たとえば `AssocList Int String` になる。
- **具体型**とは、`Map Int String` のように、型引数がすべて埋まった型のことである。値が持てるのは、具体型だけである。`Maybe` は型コンストラクタで、`Maybe String` のように型を渡すと具体型になる。

### 型コンストラクタの部分適用

- 関数を部分適用して新しい関数を作れるように、型コンストラクタも部分適用して、新しい型コンストラクタを作れる。
- 整数から何かへのマップ（`Data.Map`）を表す型は、次のどちらでも書ける。

```haskell
type IntMap v = Map Int v
```

```haskell
type IntMap = Map Int
```

- どちらの場合も、`IntMap` は型引数を 1 つ取る型コンストラクタである。その引数が、整数が指す値の型になる。
- `Data.Map` を修飾付きでインポートしているなら、型コンストラクタにもモジュール名を付ける。`type IntMap = Map.Map Int` と書く。

### 型シノニムは値コンストラクタではない

- `IntMap` や `AssocList` という型シノニムを作っても、`AssocList [(1,2),(4,5),(7,9)]` のようには書けない。別の名前で型を呼べるようになっただけである。
- `[(1,2),(3,5),(8,9)] :: AssocList Int Int` とは書ける。中の数は `Int` になるが、ふつうの「整数のペアのリスト」として使える。
- 型シノニム（と、型全般）は、Haskell の**型の部分**でしか使えない。型の部分とは、新しい型を定義しているところ（`data` 宣言と `type` 宣言）と、`::` の後ろである。`::` は、型宣言と型注釈に出てくる。

<details>
<summary><code>data</code> と <code>type</code> のちがい、5 章とのつながり（原著外の補足）</summary>

| | `data` | `type` |
|---|---|---|
| すること | 新しい型を作る | すでにある型に別名を付ける |
| 値コンストラクタ | できる | できない |
| 元の型との関係 | 別の型。混ぜると型エラーになる | 同じ型。どちらを書いても通る |
| 例 | `data Point = Point Float Float` | `type Name = String` |

- `Name` と `PhoneNumber` は、どちらも `String` の別名である。だから、`inPhoneBook` に名前と番号を逆に渡しても、型エラーにはならない。型シノニムは、読む人のためのもので、コンパイラに取りちがえを見つけてもらうためのものではない。
- 関数と型コンストラクタは、同じ形をしている。

| | 関数（5.1 節） | 型コンストラクタ |
|---|---|---|
| 引数を全部渡す | `max 4 5` は値 | `Map Int String` は具体型 |
| 引数を一部だけ渡す | `max 4` は、引数を 1 つ取る関数 | `Map Int` は、型引数を 1 つ取る型コンストラクタ |
| 引数を省いて定義する | `foo = max 4`（`foo x = max 4 x` と同じ） | `type IntMap = Map Int`（`type IntMap v = Map Int v` と同じ） |

- この対応は、7.11 節の「種類」で、型の型としてはっきり書かれる。

</details>

## Either

- 型引数を 2 つ取るデータ型に、`Either a b` がある。おおよそ次のように定義されている。

```haskell
data Either a b = Left a | Right b deriving (Eq, Ord, Read, Show)
```

- 値コンストラクタが 2 つある。`Left` を使えば中身は `a` 型、`Right` を使えば中身は `b` 型である。つまり、2 つの型のどちらかの値を入れておける。
- `Either a b` 型の値を受け取ったら、ふつうは `Left` と `Right` の両方でパターンマッチして、どちらだったかで処理を分ける。

```haskell
ghci> Right 20
Right 20
ghci> Left "w00t"
Left "w00t"
ghci> :t Right 'a'
Right 'a' :: Either a Char
ghci> :t Left True
Left True :: Either Bool b
```

### Maybe では足りないとき

- これまで、失敗するかもしれない計算の結果は、`Maybe a` で表してきた。しかし、`Nothing` は「失敗した」ということしか伝えない。
- 失敗のしかたが 1 つしかない関数や、失敗の理由に興味がないときは、それでよい。`Data.Map` の `lookup` が失敗するのは、キーがマップになかったときだけである。
- 関数がなぜ、どのように失敗したかを知りたいときは、ふつう結果の型を `Either a b` にする。`a` は失敗について何かを伝える型、`b` は成功した計算の結果の型である。
- だから、エラーには `Left` を、結果には `Right` を使う。

### ロッカーの例

- 高校にロッカーがあり、それぞれに暗証番号がある。生徒がロッカーを使いたいときは、ほしいロッカーの番号を管理人に伝え、暗証番号を教えてもらう。すでにだれかが使っているロッカーなら、暗証番号は教えてもらえず、別のロッカーを選ばなければならない。
- ロッカーを `Data.Map` のマップで表す。ロッカー番号から、「使用中かどうか」と「暗証番号」のペアへの対応である。

```haskell
import qualified Data.Map as Map

data LockerState = Taken | Free deriving (Show, Eq)

type Code = String

type LockerMap = Map.Map Int (LockerState, Code)
```

- ロッカーが使用中か空きかを表す、新しいデータ型を作っている。暗証番号と、マップの型には、型シノニムを付けている。
- 暗証番号を調べる関数を作る。結果は `Either String Code` 型で表す。失敗のしかたが 2 つあるからである。ロッカーが使用中の場合と、その番号のロッカーがない場合である。失敗したら、何が起きたかを `String` で伝える。

```haskell
lockerLookup :: Int -> LockerMap -> Either String Code
lockerLookup lockerNumber map =
    case Map.lookup lockerNumber map of
        Nothing -> Left $ "Locker number " ++ show lockerNumber ++ " doesn't exist!"
        Just (state, code) -> if state /= Taken
                                then Right code
                                else Left $ "Locker " ++ show lockerNumber ++ " is already taken!"
```

- マップをふつうに `lookup` する。`Nothing` なら、ロッカーがないと伝える `Left` を返す。
- 見つかったら、使用中かどうかを調べる。使用中なら、そう伝える `Left` を返す。空いていれば、暗証番号を入れた `Right` を返す。
- 結果は `Right String` だが、型シノニムのおかげで、型宣言が説明にもなっている。

```haskell
lockers :: LockerMap
lockers = Map.fromList
    [(100,(Taken,"ZD39I"))
    ,(101,(Free,"JAH3I"))
    ,(103,(Free,"IQSA9"))
    ,(105,(Free,"QOTSA"))
    ,(109,(Taken,"893JJ"))
    ,(110,(Taken,"99292"))
    ]
```

```haskell
ghci> lockerLookup 101 lockers
Right "JAH3I"
ghci> lockerLookup 100 lockers
Left "Locker 100 is already taken!"
ghci> lockerLookup 102 lockers
Left "Locker number 102 doesn't exist!"
ghci> lockerLookup 110 lockers
Left "Locker 110 is already taken!"
ghci> lockerLookup 105 lockers
Right "QOTSA"
```

- 結果を `Maybe a` で表すこともできたが、それでは暗証番号をもらえなかった理由がわからない。`Either` なら、失敗についての情報が結果の型に入る。

<details>
<summary><code>lockerLookup</code> は、これまでの節の部品でできている（原著外の補足）</summary>

| 部品 | 学んだ節 | ここでの役割 |
|---|---|---|
| `Map.lookup` と `Maybe` | 6.2 節、6.3 節 | 番号があるかどうかを調べる |
| `case` 式 | 3.5 節 | `Nothing` と `Just` で場合分けする |
| タプルのパターン `(state, code)` | 3.1 節 | ペアを分解する |
| `data LockerState = Taken \| Free deriving (Show, Eq)` | 7.1 節、7.5 節 | 「使用中か空きか」を、`Bool` ではなく専用の型で表す。`/=` を使うために `Eq` を導出している |
| `type` | この節 | `String` と `Map.Map ...` に、意味のわかる名前を付ける |
| `$` | 5.6 節 | `Left ("..." ++ ...)` の括弧を省く |

失敗を表す 3 つの方法を並べる。

| 方法 | 失敗したとき | 失敗の理由 | 型からわかること |
|---|---|---|---|
| `head []` のような実行時エラー（1.3 節） | プログラムが止まる | メッセージが出る | 何もわからない |
| `Maybe a`（6.2 節） | `Nothing` | わからない | 失敗するかもしれない |
| `Either e a` | `Left e` | `e` 型の値として受け取れる | 失敗するかもしれない。理由は `e` 型 |

- `Left` がエラーなのは、習慣による。「正しい」と「右」がどちらも right なので、成功を `Right` にする、と覚えられる。この習慣は、7.10 節の `Functor` のインスタンスにも現れる。

</details>

## Ruby との違い

<details>
<summary>型の別名と、失敗の伝え方（原著外の補足）</summary>

**型シノニム。** Ruby のコードには型を書かないので、型の別名も言語にはない。型注釈用の RBS には、同じ目的の `type` がある（`type name = String`）。ふだんの Ruby では、引数名（`name`、`phone_number`）が、同じ役割をしている。

**Either。** Ruby で失敗の理由を伝えるには、ふつう例外を使う。

```ruby
LOCKERS = { 100 => [:taken, "ZD39I"], 101 => [:free, "JAH3I"] }

def locker_lookup(n)
  state, code = LOCKERS.fetch(n) { raise KeyError, "Locker number #{n} doesn't exist!" }
  raise ArgumentError, "Locker #{n} is already taken!" if state == :taken
  code
end

locker_lookup(101)   # => "JAH3I"
locker_lookup(100)   # ArgumentError: Locker 100 is already taken!
locker_lookup(102)   # KeyError: Locker number 102 doesn't exist!
```

| | Ruby | Haskell |
|---|---|---|
| 理由のない失敗 | `nil` を返す | `Nothing` を返す（`Maybe a`） |
| 理由のある失敗 | 例外を投げる（`raise`） | `Left 理由` を返す（`Either e a`） |
| 失敗が伝わる経路 | 戻り値とは別の経路。`rescue` するところまで、呼び出し元をさかのぼる | 戻り値そのもの。ふつうの値として受け渡す |
| 失敗するかどうか | メソッドの見た目からはわからない。ドキュメントや実装を読む | 戻り値の型（`Either String Code`）に書いてある |
| 失敗を無視する | `rescue` を書かなければ、そのまま進む（落ちるまで気づかない） | `Right` の中身を使うには、パターンマッチで `Left` の場合も扱うことになる |

- Ruby でも、`[:ok, value]` と `[:error, message]` のような配列を返して、戻り値で失敗を伝えることはある。`Either` は、その形に型を付けたものと言える。
- `LockerState` を `Taken | Free` にしているのは、Ruby で `true`/`false` の代わりに `:taken`/`:free` というシンボルを使うのと同じ理由である。読んだときに意味がわかる。ちがいは、Haskell では `Taken` と `Free` 以外の値が入らないことである。

</details>
