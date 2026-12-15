# 7.9 Yes と No の型クラス

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.9 節の要約。

## JavaScript のような真偽の判定

- JavaScript など、型付けの弱い言語では、`if` 式の条件にほとんど何でも書ける。`if (0)`、`if ("")`、`if (false)` は、どれも偽として扱われる。`if ("WHAT")` は真として扱われる。JavaScript は、空でない文字列を「真っぽい値」とみなすからである。
- Haskell では、真偽を表すには `Bool` だけを使うほうがよい。それでも、練習として、JavaScript のような振る舞いを実装してみる。

## YesNo 型クラス

```haskell
class YesNo a where
    yesno :: a -> Bool
```

- `YesNo` 型クラスは、関数を 1 つだけ定義する。その関数は、「真っぽさ」の考えを持つ型の値を 1 つ受け取り、それが真か偽かをはっきり答える。
- 関数の中での `a` の使われ方から、`a` は具体型でなければならないとわかる。

### インスタンスを定義する

- 数は、JavaScript と同じく、0 でなければ真っぽく、0 なら偽っぽいとする。

```haskell
instance YesNo Int where
    yesno 0 = False
    yesno _ = True
```

- 空リスト（文字列も含む）は偽っぽく、空でないリストは真っぽい。

```haskell
instance YesNo [a] where
    yesno [] = False
    yesno _ = True
```

- 型引数 `a` を書いて、リストを具体型にしている。リストの中身の型については、何も仮定していない。
- `Bool` 自身も、真と偽を持っている。

```haskell
instance YesNo Bool where
    yesno = id
```

- `id` は標準ライブラリの関数で、引数を受け取り、同じものを返す。
- `Maybe a` もインスタンスにする。

```haskell
instance YesNo (Maybe a) where
    yesno (Just _) = True
    yesno Nothing = False
```

- `Maybe` の中身については何も仮定していないので、型クラス制約は要らない。`Just` なら真っぽく、`Nothing` なら偽っぽいと言っているだけである。
- それでも、`Maybe` ではなく `(Maybe a)` と書かなければならない。`Maybe -> Bool` という関数は存在できないが（`Maybe` は具体型ではない）、`Maybe a -> Bool` なら問題ないからである。
- 7.7 節の `Tree a` は、空の木を偽っぽく、それ以外を真っぽいとする。

```haskell
instance YesNo (Tree a) where
    yesno EmptyTree = False
    yesno _ = True
```

- 7.8 節の信号機は、赤なら止まり、それ以外なら進むとする。

```haskell
instance YesNo TrafficLight where
    yesno Red = False
    yesno _ = True
```

### 使ってみる

```haskell
ghci> yesno $ length []
False
ghci> yesno "haha"
True
ghci> yesno ""
False
ghci> yesno $ Just 0
True
ghci> yesno True
True
ghci> yesno EmptyTree
False
ghci> yesno []
False
ghci> yesno [0,0,0]
True
ghci> :t yesno
yesno :: (YesNo a) => a -> Bool
```

## yesnoIf

- `if` をまねた、`YesNo` の値で働く関数を作る。

```haskell
yesnoIf :: (YesNo y) => y -> a -> a -> a
yesnoIf yesnoVal yesResult noResult = if yesno yesnoVal then yesResult else noResult
```

- 真偽っぽい値と、2 つの値を受け取る。真っぽければ 1 つ目を、そうでなければ 2 つ目を返す。

```haskell
ghci> yesnoIf [] "YEAH!" "NO!"
"NO!"
ghci> yesnoIf [2,3,4] "YEAH!" "NO!"
"YEAH!"
ghci> yesnoIf True "YEAH!" "NO!"
"YEAH!"
ghci> yesnoIf (Just 500) "YEAH!" "NO!"
"YEAH!"
ghci> yesnoIf Nothing "YEAH!" "NO!"
"NO!"
```

<details>
<summary>この節は、7.8 節までの部品の組み合わせである（原著外の補足）</summary>

| インスタンス宣言 | インスタンスにしているもの | 型引数の扱い | 学んだ節 |
|---|---|---|---|
| `instance YesNo Int` | 標準の型 | なし | 2.2 節 |
| `instance YesNo Bool` | 標準の型 | なし | 7.1 節 |
| `instance YesNo [a]` | 標準の型コンストラクタに型引数を与えたもの | `a` は何でもよい | 7.4 節 |
| `instance YesNo (Maybe a)` | 同上 | `a` は何でもよい | 7.4 節、7.8 節 |
| `instance YesNo (Tree a)` | 自分で作った型コンストラクタに型引数を与えたもの | `a` は何でもよい | 7.7 節 |
| `instance YesNo TrafficLight` | 自分で作った型 | なし | 7.8 節 |

- **型クラスを先に作り、型をあとから入れている。** `Int` や `Bool` や `Maybe` は、`YesNo` ができる前からあった型である。それらの定義には手を入れずに、`instance` 宣言だけで仲間に入れている。
- **`yesno` という 1 つの名前で、型ごとにちがう処理が動く。** どの実装を使うかは、引数の型で決まる。`yesnoIf` は `(YesNo y) =>` という制約だけを書いていて、インスタンスが増えれば、何もしなくても使える型が増える。
- `yesno $ Just 0` は `True` である。`Maybe` のインスタンスは、`Just` かどうかだけを見て、中身は見ないからである。
- `yesno 0` と書くと、手元の GHC 9.14 では型があいまいだというエラーになった。`0` は `Int` にも `Double` にもなれる（2.4 節）が、`YesNo` のインスタンスにしたのは `Int` だけで、どれを選ぶかを決められないからである。`yesno (0 :: Int)` と書けば `False` になる。`yesno $ length []` が動くのは、`length` の戻り値が `Int` と決まっているからである。

</details>

## Ruby との違い

<details>
<summary>Ruby は、真偽の判定が言語に組み込まれている（原著外の補足）</summary>

Ruby の `if` は、どんな値でも条件に取れる。偽として扱われるのは、`nil` と `false` だけである。

```ruby
[0, "", [], nil, false, true].each do |v|
  puts "#{v.inspect} => #{v ? 'YEAH!' : 'NO!'}"
end
# 0 => YEAH!
# "" => YEAH!
# [] => YEAH!
# nil => NO!
# false => NO!
# true => YEAH!
```

| 値 | JavaScript | Ruby | この節の `yesno` | Haskell の `if` |
|---|---|---|---|---|
| `0` | 偽 | 真 | 偽 | 型エラー |
| 空文字列 | 偽 | 真 | 偽 | 型エラー |
| 空の配列・リスト | 真 | 真 | 偽 | 型エラー |
| `nil` / `Nothing` | 偽（`null`） | 偽 | 偽 | 型エラー |
| `false` / `False` | 偽 | 偽 | 偽 | 偽 |

| | Ruby | Haskell |
|---|---|---|
| `if` の条件に書けるもの | どんな値でも | `Bool` だけ |
| 真偽の決め方 | 言語が決めている。`nil` と `false` だけが偽。変えられない | `Bool` 以外は、自分で関数を呼んで `Bool` にする（`null xs`、`x == 0`） |
| 型ごとの判定 | `empty?`、`zero?`、`nil?` など、型ごとに別の名前のメソッド | `YesNo` のように型クラスを作れば、1 つの名前（`yesno`）にまとめられる |

- **真偽の規則を、ライブラリとして書ける。** Ruby の「`nil` と `false` だけが偽」は言語の仕様で、利用者には変えられない。この節では、同じ種類の規則を、型クラスとインスタンスという、ふつうのコードで書いている。規則がどこにあるかは、`instance` 宣言を読めばわかる。
- **それでも、原著は `Bool` を使うほうがよいと書いている。** Ruby で `if user` と書くと、`user` が `nil` でないことを確かめているのか、`false` でないことを確かめているのかは、文脈で読み取る。Haskell では、`Maybe` ならパターンマッチ、リストなら `null`、と確かめ方を書き分けるので、何を確かめているかがコードに出る。
- Rails の `blank?` と `present?` は、`YesNo` に近い発想である。`nil`、`false`、空文字列、空の配列などを、まとめて「空っぽい」とみなす。Ruby ではオープンクラスで各クラスにメソッドを足して実現し、Haskell では型クラスのインスタンスを足して実現する。

</details>
