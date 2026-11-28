# 4.2 さらにいくつかの再帰関数

『すごいHaskellたのしく学ぼう！』第 4 章「Hello 再帰！」の 4.2 節の要約。

標準ライブラリにある関数を、再帰で自分で書いてみる。

## replicate

- `replicate` は、回数と値を受け取り、その値を回数ぶん並べたリストを返す。`replicate 3 5` は `[5,5,5]` である。
- 基底部は、回数が 0 以下のときである。0 回並べると空リストになる。

```haskell
replicate' :: (Num i, Ord i) => i -> a -> [a]
replicate' n x
    | n <= 0    = []
    | otherwise = x:replicate' (n-1) x
```

- 条件が真偽値の式なので、パターンではなくガードを使っている。
- `Num` は `Ord` のサブクラスではない。数であっても、順序を付けられるとはかぎらないからである（複素数など）。引き算と比較の両方をするので、`Num` と `Ord` の両方の型クラス制約を書く。

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

`replicate' 3 5` の動き。右向きの矢印が呼び出し、左向きの点線が戻り値である。

```mermaid
sequenceDiagram
    participant A as replicate' 3 5
    participant B as replicate' 2 5
    participant C as replicate' 1 5
    participant D as replicate' 0 5

    A->>B: 5 を 2 回並べたリストは？
    B->>C: 5 を 1 回並べたリストは？
    C->>D: 5 を 0 回並べたリストは？
    Note over D: 基底部。n が 0 以下
    D-->>C: []
    Note over C: 先頭に 5 を付ける
    C-->>B: [5]
    Note over B: 先頭に 5 を付ける
    B-->>A: [5,5]
    Note over A: 先頭に 5 を付ける
```

- 行きでは、回数が `3`、`2`、`1`、`0` と減っていく。値 `5` は変わらない。
- 帰りで、戻ってきたリストの先頭に `5` を 1 つずつ付ける。結果は `[5,5,5]` になる。

</details>

## take

- `take` は、リストの先頭から指定した数の要素を取り出す。`take 3 [5,4,3,2,1]` は `[5,4,3]` である。
- 基底部は 2 つある。
  - 取り出す数が 0 以下のとき、空リストを返す。
  - リストが空のとき、空リストを返す。

```haskell
take' :: (Num i, Ord i) => i -> [a] -> [a]
take' n _
    | n <= 0   = []
take' _ []     = []
take' n (x:xs) = x : take' (n-1) xs
```

- 1 つ目のパターンでは、リストの中身を使わないので `_` にしている。
- 1 つ目のガードには `otherwise` がない。`n` が 0 より大きいときは、次のパターンに進む。
- 3 つ目のパターンで、リストを先頭と残りに分ける。先頭の要素のあとに、残りから `n-1` 個取り出したリストをつなげる。

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

`take' 3 [5,4,3,2,1]` の動き。

```mermaid
sequenceDiagram
    participant A as take' 3 [5,4,3,2,1]
    participant B as take' 2 [4,3,2,1]
    participant C as take' 1 [3,2,1]
    participant D as take' 0 [2,1]

    Note over A: 5 と [4,3,2,1] に分ける
    A->>B: 残りから 2 個取ると？
    Note over B: 4 と [3,2,1] に分ける
    B->>C: 残りから 1 個取ると？
    Note over C: 3 と [2,1] に分ける
    C->>D: 残りから 0 個取ると？
    Note over D: 基底部。n が 0 以下
    D-->>C: []
    Note over C: 先頭に 3 を付ける
    C-->>B: [3]
    Note over B: 先頭に 4 を付ける
    B-->>A: [4,3]
    Note over A: 先頭に 5 を付ける
```

- 呼び出すたびに、取り出す数とリストの両方が小さくなる。
- ここでは、取り出す数が先に `0` になって止まった。残りの `[2,1]` は使われない。
- `take' 3 [5,4]` のようにリストのほうが短いときは、リストが先に空になり、2 つ目の基底部 `take' _ []` で止まる。

</details>

## reverse

- `reverse` は、リストを逆順にする。
- 基底部は空リストである。空リストを逆順にしても、空リストである。
- それ以外は、残りを逆順にしたリストの末尾に、先頭の要素を付ける。

```haskell
reverse' :: [a] -> [a]
reverse' [] = []
reverse' (x:xs) = reverse' xs ++ [x]
```

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

`reverse' [1,2,3]` の動き。

```mermaid
sequenceDiagram
    participant A as reverse' [1,2,3]
    participant B as reverse' [2,3]
    participant C as reverse' [3]
    participant D as reverse' []

    Note over A: 1 と [2,3] に分ける
    A->>B: [2,3] を逆順にすると？
    Note over B: 2 と [3] に分ける
    B->>C: [3] を逆順にすると？
    Note over C: 3 と [] に分ける
    C->>D: [] を逆順にすると？
    Note over D: 基底部。空リスト
    D-->>C: []
    Note over C: 末尾に 3 を付ける
    C-->>B: [3]
    Note over B: 末尾に 2 を付ける
    B-->>A: [3,2]
    Note over A: 末尾に 1 を付ける
```

- 帰りで、自分が持っていた先頭の要素を、戻ってきたリストの末尾に付ける。
- 最初に取り出した `1` は、いちばん最後に付けられる。だから逆順になる。結果は `[3,2,1]` である。

</details>

## repeat

- Haskell は無限リストを扱えるので、基底部がなくてもよい場合がある。基底部のない再帰は、終わらないか、無限のデータ構造を作る。
- `repeat` は、値を受け取り、その値だけが無限に並ぶリストを返す。

```haskell
repeat' :: a -> [a]
repeat' x = x:repeat' x
```

- `repeat 3` は `3:repeat 3`、`3:(3:repeat 3)`、`3:(3:(3:repeat 3))` と続き、評価は終わらない。
- 無限リストは、好きなところで切って使える。`take 5 (repeat 3)` は `[3,3,3,3,3]` で、`replicate 5 3` と同じ結果になる。

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

`take' 2 (repeat' 3)` の動き。`repeat'` には基底部がないので、ほかの関数とは図の形がちがう。

```mermaid
sequenceDiagram
    participant T as take'
    participant R as repeat' 3

    Note over T: あと 2 個ほしい
    T->>R: 先頭の要素は？
    R-->>T: 3 と、まだ評価していない続き
    Note over T: あと 1 個ほしい
    T->>R: 続きの先頭の要素は？
    R-->>T: 3 と、まだ評価していない続き
    Note over T: あと 0 個。基底部
    Note over R: 続きは評価されないまま終わる
```

- `repeat' 3` は、無限リストを最後まで作ってから返すのではない。求められたぶんだけ、1 個ずつ作る（遅延評価）。
- 止めているのは `take'` の基底部である。`take'` が「もう要らない」となった時点で、`repeat'` の続きは評価されなくなる。
- `take'` を使わずに `repeat' 3` をそのまま表示しようとすると、求める側が止まらないので、終わらない。

</details>

## zip

- `zip` は、2 つのリストを受け取り、同じ位置の要素を組にしたリストを返す。長さがちがうときは、短いほうに合わせる。`zip [1,2,3] [2,3]` は `[(1,2),(2,3)]` である。
- リストが 2 つあるので、基底部も 2 つある。どちらかが空なら、空リストを返す。

```haskell
zip' :: [a] -> [b] -> [(a,b)]
zip' _ [] = []
zip' [] _ = []
zip' (x:xs) (y:ys) = (x,y):zip' xs ys
```

- 3 つ目のパターンで、2 つのリストの先頭を組にし、残りどうしを `zip'` した結果の前に付ける。
- `zip' [1,2,3] ['a','b']` は、最後に `zip' [3] []` に行き着いて基底部に合う。結果は `(1,'a'):(2,'b'):[]`、つまり `[(1,'a'),(2,'b')]` である。

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

`zip' [1,2,3] ['a','b']` の動き。

```mermaid
sequenceDiagram
    participant A as zip' [1,2,3] ['a','b']
    participant B as zip' [2,3] ['b']
    participant C as zip' [3] []

    Note over A: 先頭の 1 と 'a' を組にする
    A->>B: 残りどうしを zip すると？
    Note over B: 先頭の 2 と 'b' を組にする
    B->>C: 残りどうしを zip すると？
    Note over C: 基底部。2 つ目のリストが空
    C-->>B: []
    Note over B: 先頭に (2,'b') を付ける
    B-->>A: [(2,'b')]
    Note over A: 先頭に (1,'a') を付ける
```

- 呼び出すたびに、2 つのリストが両方とも 1 つずつ短くなる。
- 短いほうの `['a','b']` が先に空になり、そこで止まる。長いほうに残った `3` は使われない。

</details>

## elem

- `elem` は、値がリストに含まれているかどうかを調べる。
- 基底部は空リストである。空リストには何も含まれないので、`False` を返す。

```haskell
elem' :: (Eq a) => a -> [a] -> Bool
elem' a [] = False
elem' a (x:xs)
    | a == x    = True
    | otherwise = a `elem'` xs
```

- 先頭の要素が探している値なら `True` を返す。ちがえば、残りのリストを調べる。
- 等しいかどうかを比べるだけなので、型クラス制約は `Eq` である。

<details>
<summary>再帰呼び出しの図（原著外の補足）</summary>

``4 `elem'` [3,4,5]`` の動き。

```mermaid
sequenceDiagram
    participant A as elem' 4 [3,4,5]
    participant B as elem' 4 [4,5]

    Note over A: 先頭は 3。4 とちがう
    A->>B: 残りの [4,5] に 4 はある？
    Note over B: 先頭は 4。見つかった
    B-->>A: True
    Note over A: そのまま返す
```

- 見つかった時点で `True` を返す。残りの `[5]` は調べない。
- ほかの関数とちがい、帰りには何もしない。戻ってきた値をそのまま返すだけである。
- 見つからないときは、空リストまで進んで基底部に合い、`False` が戻ってくる。

</details>

## Ruby との違い

<details>
<summary>Ruby の組み込みメソッドとの対応（原著外の補足）</summary>

この節の関数は、どれも Ruby の組み込みメソッドに対応するものがある。

| Haskell | Ruby | 結果 |
|---|---|---|
| `replicate 3 5` | `Array.new(3, 5)` | `[5, 5, 5]` |
| `take 3 [5,4,3,2,1]` | `[5, 4, 3, 2, 1].take(3)` | `[5, 4, 3]` |
| `reverse [1,2,3]` | `[1, 2, 3].reverse` | `[3, 2, 1]` |
| `take 5 (repeat 3)` | `[3].cycle.take(5)` | `[3, 3, 3, 3, 3]` |
| `zip [1,2,3] [2,3]` | `[1, 2, 3].zip([2, 3])` | 下で説明 |
| ``4 `elem` [3,4,5]`` | `[3, 4, 5].include?(4)` | `True` / `true` |

ちがいは 2 つある。

**zip の長さの合わせ方**

```ruby
[1, 2, 3].zip([2, 3])   # => [[1, 2], [2, 3], [3, nil]]
[1, 2].zip([2, 3, 4])   # => [[1, 2], [2, 3]]
```

- Haskell の `zip` は、短いほうに合わせる。
- Ruby の `zip` は、レシーバの長さに合わせる。引数のほうが短いと、足りないところが `nil` になる。

**無限リスト**

```ruby
[3].cycle.take(5)                                   # => [3, 3, 3, 3, 3]
(1..Float::INFINITY).lazy.map { |x| x * 2 }.first(3)   # => [2, 4, 6]
```

- Haskell のリストは、はじめから遅延評価である。`repeat' x = x:repeat' x` のように、ふつうの再帰で無限リストを作れる。
- Ruby の配列は、作った時点で全部の要素を持つ。無限に続くものは、`cycle` が返す `Enumerator` や、`lazy` を付けた `Enumerator::Lazy` で扱う。ふつうのメソッドで基底部のない再帰を書くと、`SystemStackError` になる。

</details>
