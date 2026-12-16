# 6.3 キーから値へのマッピング

『すごいHaskellたのしく学ぼう！』第 6 章「モジュール」の 6.3 節の要約。

## 連想リスト

- **連想リスト**（辞書ともいう）は、キーと値の組を、順番を気にせずに持っておくためのリストである。たとえば、名前をキー、電話番号を値にする。
- Haskell でいちばん単純な表し方は、ペアのリストである。ペアの 1 つ目がキー、2 つ目が値になる。

```haskell
phoneBook =
    [("betty","555-2938")
    ,("bonnie","452-2928")
    ,("patsy","493-2928")
    ,("lucille","205-2928")
    ,("wendy","939-8282")
    ,("penny","853-2492")
    ]
```

- 連想リストでいちばんよく行うのは、キーで値を探すことである。

```haskell
findKey :: (Eq k) => k -> [(k,v)] -> v
findKey key xs = snd . head . filter (\(k,v) -> key == k) $ xs
```

- キーが一致する組だけを残し、その先頭を取り、値を取り出す。
- ただし、キーが見つからないと、空リストに `head` を使うことになり、実行時エラーになる。プログラムが簡単に落ちるのは避けたいので、6.2 節の `Maybe` を使う。見つかれば `Just 値` を、見つからなければ `Nothing` を返す。

```haskell
findKey :: (Eq k) => k -> [(k,v)] -> Maybe v
findKey key [] = Nothing
findKey key ((k,v):xs)
    | key == k  = Just v
    | otherwise = findKey key xs
```

- これは、第 4 章の再帰そのものである。基底部があり、リストを先頭と残りに分け、再帰呼び出しをしている。この形は畳み込みで書ける。

```haskell
findKey :: (Eq k) => k -> [(k,v)] -> Maybe v
findKey key xs = foldr (\(k,v) acc -> if key == k then Just v else acc) Nothing xs
```

- リストをたどるお決まりの再帰は、自分で再帰を書くより、畳み込みで書くほうがよい。`foldr` と書いてあれば畳み込みだとすぐにわかるが、再帰は読んで確かめなければならない。

```haskell
ghci> findKey "penny" phoneBook
Just "853-2492"
ghci> findKey "betty" phoneBook
Just "555-2938"
ghci> findKey "wilma" phoneBook
Nothing
```

- いま作ったのは、`Prelude` の `lookup` と同じ関数である。

<details>
<summary><code>findKey</code> の 3 つの版は、これまでの章の復習になっている（原著外の補足）</summary>

| 版 | 使っている道具 | キーがないとき |
|---|---|---|
| 1 つ目 | `filter`（5.3 節）、関数合成と `$`（5.6、5.7 節） | 実行時エラー |
| 2 つ目 | 再帰（第 4 章）、パターンマッチとガード（第 3 章） | `Nothing` |
| 3 つ目 | `foldr`（5.5 節） | `Nothing` |

- 型が `v` から `Maybe v` に変わったことで、「見つからないかもしれない」が型に現れた。呼ぶ側は、型を見るだけでそれがわかる。
- 3 つ目は、5.5 節の `elem'` と同じ形である。初期値が「見つかっていない」（`False` と `Nothing`）で、見つけたら結果を差し替える。
- `foldr` なので、見つけたところで残りを使わずに止まる（5.5 節の `containsThree` と同じ）。

</details>

## Data.Map

- 連想リストでは、値を探すのに、見つかるまでリストを先頭からたどる。`Data.Map` モジュールの**マップ**は、ずっと速い。内部が木で実装されているからである。便利な関数もたくさんある。
- `Data.Map` は `Prelude` や `Data.List` と同じ名前の関数をエクスポートしているので、修飾付きでインポートする（6.1 節）。

```haskell
import qualified Data.Map as Map
```

### fromList

- `Map.fromList` は、連想リストを受け取り、同じ対応を持つマップを返す。

```haskell
ghci> Map.fromList [(3,"shoes"),(4,"trees"),(9,"bees")]
fromList [(3,"shoes"),(4,"trees"),(9,"bees")]
ghci> Map.fromList [("kima","greggs"),("jimmy","mcnulty"),("jay","landsman")]
fromList [("jay","landsman"),("jimmy","mcnulty"),("kima","greggs")]
ghci> Map.fromList [("MS",1),("MS",2),("MS",3)]
fromList [("MS",3)]
```

- マップは、`fromList` と連想リストの形で表示される。
- 同じキーが複数あると、最後のものだけが残る。

```haskell
Map.fromList :: (Ord k) => [(k, v)] -> Map.Map k v
```

- `Map.Map k v` は、「キーが `k` 型、値が `v` 型のマップ」である。
- 連想リストでは、キーは等しいかどうかを比べられれば（`Eq`）よかった。マップでは、順序を付けられなければ（`Ord`）ならない。キーを木に並べるために、順序が要るからである。
- キーが `Ord` のインスタンスでない場合を除いて、キーと値の対応には `Data.Map` を使うのがよい。

<details>
<summary>なぜ <code>Ord</code> が要るのか: 木は大小で道を選ぶ（原著外の補足）</summary>

連想リストは、先頭から 1 つずつ「このキーか」を調べる。使うのは `==` だけなので、`Eq` で足りる。

マップは、キーを大小の順に並べた木を持っている。探すときは、「探しているキーは、このキーより小さいか、大きいか」で、左右のどちらに進むかを決める。大小を比べるので、`Ord` が要る。

```
連想リスト:  betty → bonnie → patsy → lucille → wendy → penny    先頭から順に調べる

マップ:              lucille
                    /       \
               bonnie       penny        1 回比べるたびに、半分を捨てられる
               /           /     \
           betty       patsy     wendy
```

（木の形は説明のための例で、実際の内部の形とはかぎらない。）

- 4.3 節のクイックソートが、ピボットとの大小でリストを 2 つに分けたのと同じ考え方である。
- 上の出力で、`"kima"`、`"jimmy"`、`"jay"` の順に渡したのに、`"jay"`、`"jimmy"`、`"kima"` の順で表示されたのも、このためである。マップは、渡した順番ではなく、キーの順番で並ぶ。
- 2.4 節の型クラスが、ここで働いている。`(Ord k) =>` という制約が、「このデータ構造が使えるのは、どんなキーか」を型で伝えている。

</details>

### lookup、insert、size

```haskell
phoneBook :: Map.Map String String
phoneBook = Map.fromList
    [("betty","555-2938")
    ,("bonnie","452-2928")
    ,("patsy","493-2928")
    ,("lucille","205-2928")
    ,("wendy","939-8282")
    ,("penny","853-2492")
    ]
```

| 関数 | 型 | 働き |
|---|---|---|
| `Map.lookup` | `(Ord k) => k -> Map.Map k a -> Maybe a` | キーで値を探す。あれば `Just`、なければ `Nothing` |
| `Map.insert` | `(Ord k) => k -> a -> Map.Map k a -> Map.Map k a` | キーと値を加えた、新しいマップを返す |
| `Map.size` | `Map.Map k a -> Int` | 対応の数を返す |

```haskell
ghci> Map.lookup "betty" phoneBook
Just "555-2938"
ghci> Map.lookup "grace" phoneBook
Nothing
ghci> let newBook = Map.insert "grace" "341-9021" phoneBook
ghci> Map.lookup "grace" newBook
Just "341-9021"
ghci> Map.size phoneBook
6
ghci> Map.size newBook
7
```

- `Map.insert` は、元のマップを書き換えない。`newBook` を作ったあとも、`phoneBook` は 6 件のままである。

### Map.map で値を変換する

- 電話番号を、文字列ではなく数のリストで持ちたいとする。まず、文字列から数字だけを取り出して、数のリストにする関数を作る。`isDigit` と `digitToInt` は `Data.Char` の関数である。

```haskell
string2digits :: String -> [Int]
string2digits = map digitToInt . filter isDigit
```

```haskell
ghci> string2digits "948-9282"
[9,4,8,9,2,8,2]
```

- `Map.map` は、リストの `map` と同じように働く。マップのすべての値に、関数を適用する。

```haskell
ghci> let intBook = Map.map string2digits phoneBook
ghci> :t intBook
intBook :: Map.Map String [Int]
ghci> Map.lookup "betty" intBook
Just [5,5,5,2,9,3,8]
```

### fromListWith で重複をまとめる

- 1 人が電話番号を複数持っているとする。

```haskell
phoneBook =
    [("betty","555-2938")
    ,("betty","342-2492")
    ,("bonnie","452-2928")
    ,("patsy","493-2928")
    ,("patsy","943-2929")
    ,("patsy","827-9162")
    ,("lucille","205-2928")
    ,("wendy","939-8282")
    ,("penny","853-2492")
    ,("penny","555-2111")
    ]
```

- `Map.fromList` を使うと、同じキーのものは最後の 1 つしか残らず、番号が失われる。
- `Map.fromListWith` は、キーが重複したときにどうするかを、関数で受け取る。同じキーの値が 2 つ見つかるたびに、その関数で 1 つにまとめる。

```haskell
phoneBookToMap :: (Ord k) => [(k, String)] -> Map.Map k String
phoneBookToMap xs = Map.fromListWith add xs
    where add number1 number2 = number1 ++ ", " ++ number2
```

```haskell
ghci> Map.lookup "patsy" $ phoneBookToMap phoneBook
Just "827-9162, 943-2929, 493-2928"
ghci> Map.lookup "wendy" $ phoneBookToMap phoneBook
Just "939-8282"
```

- 値を先に 1 要素のリストにしておけば、`++` でつなげるだけでよい。

```haskell
phoneBookToMap :: (Ord k) => [(k, a)] -> Map.Map k [a]
phoneBookToMap xs = Map.fromListWith (++) $ map (\(k,v) -> (k,[v])) xs
```

```haskell
ghci> Map.lookup "patsy" $ phoneBookToMap phoneBook
Just ["827-9162","943-2929","493-2928"]
```

- まとめ方は自由である。いちばん大きい値を残すことも、足し合わせることもできる。

```haskell
ghci> Map.fromListWith max [(2,3),(2,5),(2,100),(3,29),(3,22),(3,11),(4,22),(4,15)]
fromList [(2,100),(3,29),(4,22)]
ghci> Map.fromListWith (+) [(2,3),(2,5),(2,100),(3,29),(3,22),(3,11),(4,22),(4,15)]
fromList [(2,108),(3,62),(4,37)]
```

<details>
<summary><code>fromListWith</code> は、キーごとの畳み込みである（原著外の補足）</summary>

`fromListWith` に渡す関数は、5.5 節の畳み込みの 2 引数関数と同じ役割をする。同じキーの値を、1 つずつまとめていく。

| | 何をまとめるか | まとめ方 |
|---|---|---|
| `foldl (+) 0 xs` | リスト全体を 1 つの値に | `(+)` |
| `Map.fromListWith (+) xs` | 同じキーの値どうしを 1 つの値に | `(+)` |

- `(+)`、`max`、`(++)` をそのまま渡せるのは、どれも「2 つ受け取って 1 つ返す関数」だからである。5.2 節の `zipWith` に `(+)` や `max` を渡したのと、同じ形である。
- 上の出力で、番号が `"827-9162, 943-2929, 493-2928"` と、元のリストと逆の順番になっている。あとから見つかった値が、関数の 1 つ目の引数に渡されるからである。

</details>

## Ruby との違い

<details>
<summary>Ruby の Hash と、Haskell の Data.Map（原著外の補足）</summary>

`Data.Map` は、Ruby の `Hash` に当たる。連想リストは、Ruby では「2 要素の配列の配列」で、`assoc` で探せる。

```ruby
phone_book = { "betty" => "555-2938", "bonnie" => "452-2928" }

phone_book["betty"]   # => "555-2938"
phone_book["grace"]   # => nil

new_book = phone_book.merge("grace" => "341-9021")
phone_book.size       # => 2
new_book.size         # => 3
```

| | Ruby の `Hash` | Haskell の `Data.Map` |
|---|---|---|
| 作る | `{ "a" => 1 }`、`pairs.to_h` | `Map.fromList pairs` |
| 探す | `h["a"]`。なければ `nil` | `Map.lookup "a" m`。なければ `Nothing` |
| 加える | `h["a"] = 1`（書き換える）、`h.merge("a" => 1)`（新しく作る） | `Map.insert "a" 1 m`（いつも新しく作る） |
| 数 | `h.size` | `Map.size m` |
| 値を変換する | `h.transform_values { \|v\| f.(v) }` | `Map.map f m` |
| 並ぶ順番 | 入れた順 | キーの小さい順 |
| キーの条件 | `hash` と `eql?` を持つ（ほぼ何でもよい） | `Ord` のインスタンス |
| キーと値の型 | 混ぜられる | キーは `k`、値は `v` にそろえる |
| 構文 | 専用のリテラルがある | ない。ふつうの関数で作る |

- **書き換えない。** `Map.insert` は、イントロダクションの「変数に束縛した値は変えられない」のとおり、新しいマップを返す。Ruby で同じ使い方をするなら、`h["a"] = 1` ではなく `merge` である。
- **見つからないとき。** Ruby の `h["grace"]` は `nil` を返す。値として `nil` を入れてあるのか、キーがないのかは、区別できない（区別するには `key?` や `fetch` を使う）。Haskell の `Map.lookup` は、型が `Maybe a` なので、「ないかもしれない」ことを呼ぶ側が無視できない。
- **仕組みのちがい。** Ruby の `Hash` はハッシュテーブルで、キーからハッシュ値を計算して場所を決める。`Data.Map` は木で、キーの大小で場所を決める。並ぶ順番とキーの条件のちがいは、ここから来ている。
- **重複するキー。** `to_h` も `Map.fromList` も、最後のものが残る。`fromListWith` に当たることは、Ruby では `group_by` や、初期値付きの `Hash` で書く。

```ruby
pairs = [["betty", "555"], ["betty", "342"], ["patsy", "493"]]

pairs.to_h                                                           # => {"betty"=>"342", "patsy"=>"493"}
pairs.group_by(&:first).transform_values { |ps| ps.map(&:last) }     # => {"betty"=>["555", "342"], "patsy"=>["493"]}
pairs.each_with_object(Hash.new(0)) { |(k, _), acc| acc[k] += 1 }    # => {"betty"=>2, "patsy"=>1}
```

- Haskell では、ハッシュのような基本的なデータ構造も、言語の構文ではなく、モジュールの関数として用意されている。この章で `Data.Map` を扱うのは、そのためである。

</details>
