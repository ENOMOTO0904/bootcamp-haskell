# 7.7 再帰的なデータ構造

『すごいHaskellたのしく学ぼう！』第 7 章「型や型クラスを自分で作ろう」の 7.7 節の要約。

## 再帰的なデータ型

- 代数データ型の値コンストラクタは、フィールドをいくつでも（0 個でも）持てる。それぞれのフィールドは、何かの具体型でなければならない。
- それなら、フィールドの型を、定義している型そのものにもできる。こうすると、**再帰的なデータ型**を作れる。ある型の値が、同じ型の値を中に持ち、その値がまた同じ型の値を持つ、という形である。

## リストを自分で定義する

- `[5]` は、`5:[]` の糖衣構文である。`:` の左に値があり、右にリスト（ここでは空リスト）がある。
- `[4,5]` は `4:(5:[])` である。最初の `:` を見ると、やはり左に要素があり、右にリスト `(5:[])` がある。
- `3:(4:(5:6:[]))` も同じである。`:` は右結合なので、`3:4:5:6:[]` とも `[3,4,5,6]` とも書ける。
- つまり、リストは、「空リスト」か、「要素と、別のリストを `:` でつないだもの」のどちらかである。
- これを代数データ型で書く。

```haskell
data List a = Empty | Cons a (List a) deriving (Show, Read, Eq, Ord)
```

- 空リストか、先頭の値とリストの組み合わせか、のどちらかである。レコード構文で書くと、わかりやすいかもしれない。

```haskell
data List a = Empty | Cons { listHead :: a, listTail :: List a} deriving (Show, Read, Eq, Ord)
```

- `Cons` は、`:` の別の呼び名である。リストの `:` は、実は値コンストラクタで、値とリストを受け取り、リストを返す。フィールドを 2 つ持ち、1 つは `a` 型、もう 1 つは `[a]` 型である。

```haskell
ghci> Empty
Empty
ghci> 5 `Cons` Empty
Cons 5 Empty
ghci> 4 `Cons` (5 `Cons` Empty)
Cons 4 (Cons 5 Empty)
ghci> 3 `Cons` (4 `Cons` (5 `Cons` Empty))
Cons 3 (Cons 4 (Cons 5 Empty))
```

- `Cons` を中置で呼ぶと、`:` と同じ形だとわかる。`Empty` が `[]` に、``4 `Cons` (5 `Cons` Empty)`` が `4:(5:[])` に当たる。

### 中置の値コンストラクタと結合性宣言

- 記号だけでできた名前の関数は、自動で中置になる。値コンストラクタも、データ型を返す関数なので、同じことができる。

```haskell
infixr 5 :-:
data List a = Empty | a :-: (List a) deriving (Show, Read, Eq, Ord)
```

- 1 行目は**結合性宣言**である。関数を演算子として定義するとき、結合性を宣言できる（しなくてもよい）。
- 結合性宣言は、演算子がどれだけ強く結び付くかと、左結合か右結合かを決める。たとえば、`*` は `infixl 7`、`+` は `infixl 6` である。どちらも左結合（`4 * 3 * 2` は `(4 * 3) * 2`）で、`*` のほうが数字が大きいので、`+` より強く結び付く（`5 * 4 + 3` は `(5 * 4) + 3`）。
- それ以外は、`Cons a (List a)` を `a :-: (List a)` と書いただけである。

```haskell
ghci> 3 :-: 4 :-: 5 :-: Empty
(:-:) 3 ((:-:) 4 ((:-:) 5 Empty))
ghci> let a = 3 :-: 4 :-: 5 :-: Empty
ghci> 100 :-: a
(:-:) 100 ((:-:) 3 ((:-:) 4 ((:-:) 5 Empty)))
```

- `Show` を導出すると、値コンストラクタが前置の関数であるかのように表示される。だから、演算子が括弧で囲まれている（`4 + 3` は `(+) 4 3` である）。

<details>
<summary>手元の GHC では、中置のまま表示された（原著外の補足）</summary>

上の出力は原著のものである。手元の GHC 9.14 では、次のように、中置のまま表示された。

```haskell
ghci> 3 :-: 4 :-: 5 :-: Empty
3 :-: (4 :-: (5 :-: Empty))
ghci> 100 :-: a
100 :-: (3 :-: (4 :-: (5 :-: Empty)))
```

結合性は、GHCi の `:i` で調べられる。`:` と `++` は、`:-:` と同じ `infixr 5` である。

```haskell
ghci> :i :
infixr 5 :
ghci> :i ++
infixr 5 ++
ghci> :i +
infixl 6 +
ghci> :i *
infixl 7 *
```

- 5.6 節の `$` は `infixr 0`、5.7 節の `.` は `infixr 9` だった。数字が、結び付きの強さである。関数適用（空白）は、どの演算子よりも強い。

</details>

### リストをつなげる関数

- ふつうのリストの `++` は、次のように定義されている。

```haskell
infixr 5  ++
(++) :: [a] -> [a] -> [a]
[]     ++ ys = ys
(x:xs) ++ ys = x : (xs ++ ys)
```

- これを、自分のリスト用にそのまま写す。名前は `.++` にする。

```haskell
infixr 5  .++
(.++) :: List a -> List a -> List a
Empty .++ ys = ys
(x :-: xs) .++ ys = x :-: (xs .++ ys)
```

```haskell
ghci> let a = 3 :-: 4 :-: 5 :-: Empty
ghci> let b = 6 :-: 7 :-: Empty
ghci> a .++ b
(:-:) 3 ((:-:) 4 ((:-:) 5 ((:-:) 6 ((:-:) 7 Empty))))
```

- `(x :-: xs)` でパターンマッチできている。**パターンマッチとは、値コンストラクタを照合することだからである。**
- `:-:` は自分のリスト型の値コンストラクタなので、照合できる。`:` も、組み込みのリスト型の値コンストラクタなので、照合できる。`[]` も同じである。
- パターンマッチは、値コンストラクタに対して（だけ）働く。だから、ふつうの前置の値コンストラクタにも、`8` や `'a'` のようなものにも照合できる。これらは、数値型や文字型の値コンストラクタのようなものである。

<details>
<summary>4 章の再帰と、型の形が対応している（原著外の補足）</summary>

4 章の再帰関数は、どれも「空リストの場合」と「`x:xs` の場合」の 2 つに分かれていた。その 2 つは、リストという型の値コンストラクタの数である。

| 型の定義 | 関数の定義 |
|---|---|
| `Empty`（再帰しない値コンストラクタ） | 基底部（`Empty .++ ys = ys`） |
| `a :-: (List a)`（自分自身を含む値コンストラクタ） | 再帰部（`(x :-: xs) .++ ys = x :-: (xs .++ ys)`） |

- 型が再帰的に定義されているので、その型を扱う関数も再帰になる。4.4 節の「基底部を見つけ、残りを小さな問題に分ける」という考え方は、型の定義をそのままたどることだった。
- 3.1 節で `x:xs` というパターンを学んだときは、リスト専用の特別な書き方に見えた。実際には、`:` という値コンストラクタに対する、ふつうのパターンマッチである。

</details>

## 二分探索木

- **二分探索木**を実装する。1 つの要素が、左と右の 2 つの要素を指す。左の要素は小さく、右の要素は大きい。それぞれの要素も、2 つ（または 1 つ、または 0 個）の要素を指せる。つまり、それぞれの要素は、最大で 2 つの部分木を持つ。
- 二分探索木のよいところは、たとえば 5 の左の部分木にある要素はすべて 5 より小さく、右の部分木にある要素はすべて 5 より大きいと、わかっていることである。
- 8 が木にあるかを調べるなら、5 から始める。8 は 5 より大きいので、右に進む。7 に着き、8 は 7 より大きいので、また右に進む。3 回の移動で見つかる。ふつうのリスト（や、ひどく片寄った木）なら、7 回の移動が要る。
- `Data.Set` のセットと `Data.Map` のマップは、木で実装されている。ただし、ふつうの二分探索木ではなく、いつも釣り合いが取れている、平衡二分探索木である。ここでは、ふつうの二分探索木を実装する。
- 木は、「空の木」か、「値と 2 つの木を持つ要素」のどちらかである。

```haskell
data Tree a = EmptyTree | Node a (Tree a) (Tree a) deriving (Show, Read, Eq)
```

### 要素を挿入する

- 木を手で組み立てる代わりに、木と要素を受け取り、要素を挿入する関数を作る。
- 挿入したい値を、根のノードと比べる。小さければ左へ、大きければ右へ進む。空の木に着くまで、これを繰り返す。空の木に着いたら、そこに、その値を持つノードを置く。
- C のような言語では、木の中のポインタや値を書き換える。Haskell では木を書き換えられないので、左か右に進むたびに新しい部分木を作り、最後に、挿入する関数はまったく新しい木を返す。
- だから、挿入する関数の型は `a -> Tree a -> Tree a` のようになる。要素と木を受け取り、その要素が入った新しい木を返す。効率が悪そうに見えるが、遅延評価がその問題を引き受けてくれる。

```haskell
singleton :: a -> Tree a
singleton x = Node x EmptyTree EmptyTree

treeInsert :: (Ord a) => a -> Tree a -> Tree a
treeInsert x EmptyTree = singleton x
treeInsert x (Node a left right)
    | x == a = Node x left right
    | x < a  = Node a (treeInsert x left) right
    | x > a  = Node a left (treeInsert x right)
```

- `singleton` は、ノードが 1 つだけの木を作る補助関数である。
- `treeInsert` の基底部は、空の木である。空の部分木に着いたら、そこが目的の場所なので、要素を 1 つ持つ木を置く。
- 空の木でなければ、根の要素と比べる。
  - 等しければ、同じ木を返す。
  - 小さければ、根と右の部分木はそのままで、左の部分木を「値を挿入した左の部分木」に置き換えた木を返す。
  - 大きければ、その逆をする。

### 要素があるか調べる

- 基底部は、空の木である。空の木から探しても、見つからない。リストから要素を探すときの基底部と同じである。
- 空の木でなければ、根の要素と比べる。等しければ、見つかった。小さければ左の部分木を、大きければ右の部分木を調べる。

```haskell
treeElem :: (Ord a) => a -> Tree a -> Bool
treeElem x EmptyTree = False
treeElem x (Node a left right)
    | x == a = True
    | x < a  = treeElem x left
    | x > a  = treeElem x right
```

### 畳み込みで木を作る

- 木を手で組み立てる代わりに、畳み込みで、リストから木を作る。リストを 1 つずつたどって何かの値を返す処理は、ほとんどが畳み込みで書ける（5.5 節）。
- 空の木から始め、リストを右からたどり、要素を 1 つずつアキュムレータの木に挿入していく。

```haskell
ghci> let nums = [8,6,4,1,7,3,5]
ghci> let numsTree = foldr treeInsert EmptyTree nums
ghci> numsTree
Node 5 (Node 3 (Node 1 EmptyTree EmptyTree) (Node 4 EmptyTree EmptyTree)) (Node 7 (Node 6 EmptyTree EmptyTree) (Node 8 EmptyTree EmptyTree))
```

- この `foldr` では、`treeInsert` が畳み込みに使う関数（要素と木を受け取り、新しい木を返す）で、`EmptyTree` がアキュムレータの初期値である。
- 表示は読みやすくないが、構造は読み取れる。根は 5 で、2 つの部分木があり、その根は 3 と 7 である。

<details>
<summary>図: <code>numsTree</code> の形と、できていく順番（原著外の補足）</summary>

```mermaid
flowchart TD
    N5["5"] --> N3["3"]
    N5 --> N7["7"]
    N3 --> N1["1"]
    N3 --> N4["4"]
    N7 --> N6["6"]
    N7 --> N8["8"]
```

- `foldr` はリストを右からたどるので、`[8,6,4,1,7,3,5]` は `5`、`3`、`7`、`1`、`4`、`6`、`8` の順に挿入される。最初に挿入した `5` が、根になる。

| 挿入する値 | たどる道 | 置かれる場所 |
|---|---|---|
| 5 | （空の木） | 根 |
| 3 | 5 より小さい | 5 の左 |
| 7 | 5 より大きい | 5 の右 |
| 1 | 5 より小さい、3 より小さい | 3 の左 |
| 4 | 5 より小さい、3 より大きい | 3 の右 |
| 6 | 5 より大きい、7 より小さい | 7 の左 |
| 8 | 5 より大きい、7 より大きい | 7 の右 |

- `8` を探すときは、5、7、8 の順に 3 つのノードを見るだけでよい。
- 木の形は、挿入する順番で決まる。小さい順に挿入されると、片側にだけ伸びた、リストと変わらない木になる。

```haskell
ghci> foldr treeInsert EmptyTree [1,2,3,4,5]
Node 5 (Node 4 (Node 3 (Node 2 (Node 1 EmptyTree EmptyTree) EmptyTree) EmptyTree) EmptyTree) EmptyTree
```

- 原著が、`Data.Map` は「平衡」二分探索木を使っていると書いているのは、このためである。6.3 節で `Data.Map` のキーに `Ord` が必要だった理由も、`treeInsert` の型 `(Ord a) =>` と、ガードの `<` と `>` に現れている。
- `treeInsert` の引数が「要素、木」の順なのは、`foldr` に渡す関数の「要素、アキュムレータ」の順（5.5 節）に合っている。

</details>

```haskell
ghci> 8 `treeElem` numsTree
True
ghci> 100 `treeElem` numsTree
False
ghci> 1 `treeElem` numsTree
True
ghci> 10 `treeElem` numsTree
False
```

- 代数データ型は、真偽値や曜日の列挙から二分探索木まで、何でも作れる強力な仕組みである。

## Ruby との違い

<details>
<summary>nil で終わりを表すか、値コンストラクタで表すか（原著外の補足）</summary>

Ruby で同じ木を書く。書き換えない版にするため、`Data.define` と `with` を使う。

```ruby
Node = Data.define(:value, :left, :right)

def tree_insert(x, tree)
  case tree
  in nil then Node.new(x, nil, nil)
  in Node[a, left, right]
    if x == a then tree
    elsif x < a then tree.with(left: tree_insert(x, left))
    else tree.with(right: tree_insert(x, right))
    end
  end
end

def tree_elem?(x, tree)
  case tree
  in nil then false
  in Node[a, left, right]
    if x == a then true
    elsif x < a then tree_elem?(x, left)
    else tree_elem?(x, right)
    end
  end
end

t = [8, 6, 4, 1, 7, 3, 5].reverse.reduce(nil) { |acc, x| tree_insert(x, acc) }
t.value              # => 5
tree_elem?(8, t)     # => true
tree_elem?(100, t)   # => false

t2 = tree_insert(2, t)
t2.equal?(t)               # => false（新しい木）
t2.right.equal?(t.right)   # => true（通らなかった側は、同じオブジェクトを使い回している）
```

| | Ruby | Haskell |
|---|---|---|
| 空の木 | `nil` で表すことが多い | 専用の値コンストラクタ `EmptyTree` |
| 空かどうかの確認 | 忘れると `NoMethodError`（`nil.value`） | パターンマッチで `EmptyTree` の場合を書く |
| 中身の型 | 何でも入る。比べられないものを入れると、挿入のときに実行時エラー | `Tree a` の `a` で決まる。`treeInsert` の `(Ord a) =>` で、比べられる型に限られる |
| 挿入 | ふつうはノードを書き換える（`node.left = ...`） | いつも新しい木を返す |
| リスト | `Array` は、連結リストではなく配列 | `[a]` は、`:` と `[]` でできた再帰的なデータ型 |
| 演算子を自分で作る | 決まった演算子（`+`、`<<`、`<=>` など）を再定義できるだけ。優先順位は変えられない | 新しい記号を作れる。結合性と優先順位も宣言できる |

- **新しい木を返しても、全部は作り直さない。** 上の Ruby の例で、`t2.right` と `t.right` は同じオブジェクトだった。作り直すのは、根から挿入した場所までの道にあるノードだけである。Haskell の `treeInsert` も、`Node a (treeInsert x left) right` の `right` をそのまま使っている。値を書き換えられないからこそ、古い木と新しい木で、部分木を安心して共有できる。
- **`nil` は何の型の「空」でもある。** Ruby の `nil` は、空の木にも、見つからなかった値にも、未設定の変数にも使われる。Haskell では、`EmptyTree`、`Nothing`、`[]` が別々の値コンストラクタで、型もちがう。

</details>
