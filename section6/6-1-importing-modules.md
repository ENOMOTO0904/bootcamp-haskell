# 6.1 モジュールのインポート

『すごいHaskellたのしく学ぼう！』第 6 章「モジュール」の導入と 6.1 節の要約。

## モジュールとは

- **モジュール**は、関係のある関数、型、型クラスをまとめたものである。Haskell のプログラムは、モジュールの集まりである。
- コードをモジュールに分けると、次の利点がある。
  - 汎用的なモジュールは、いろいろなプログラムで使い回せる。
  - 互いにあまり依存しないモジュール（**疎結合**）に分けておけば、あとで再利用しやすい。
  - コードが目的ごとに分かれるので、扱いやすくなる。
- 標準ライブラリも、モジュールに分かれている。リストを扱うモジュール、並行処理のモジュール、複素数のモジュールなどがある。
- ここまでに使った関数、型、型クラスは、すべて `Prelude` モジュールのものである。`Prelude` は、何も書かなくてもインポートされる。

## import

- モジュールをインポートするには、`import モジュール名` と書く。関数を定義するより前に書く必要があるので、ふつうはファイルの先頭に並べる。

```haskell
import Data.List

numUniques :: (Eq a) => [a] -> Int
numUniques = length . nub
```

- `import Data.List` と書くと、`Data.List` がエクスポートしている関数を、すべてそのまま呼べるようになる。
- `nub` は `Data.List` の関数で、リストから重複する要素を取り除く。`length . nub` は、5.7 節の関数合成である。`\xs -> length (nub xs)` と同じ意味になる。

```haskell
ghci> numUniques [1,1,2,3,3,3]
3
```

## GHCi でインポートする

- GHCi では、`:m +` でモジュールを使えるようにする。複数のモジュールを一度に指定できる。

```haskell
ghci> :m + Data.List
ghci> :m + Data.List Data.Map Data.Set
```

- モジュールをインポートしているスクリプトを読み込んだ場合は、`:m +` は要らない。

## インポートのしかたを選ぶ

| 書き方 | 意味 | 呼び方 |
|---|---|---|
| `import Data.List` | すべてインポートする | `nub` |
| `import Data.List (nub, sort)` | `nub` と `sort` だけインポートする | `nub` |
| `import Data.List hiding (nub)` | `nub` 以外をインポートする | `sort` |
| `import qualified Data.Map` | **修飾付き**でインポートする | `Data.Map.filter` |
| `import qualified Data.Map as M` | 修飾付きでインポートし、短い名前を付ける | `M.filter` |

- `hiding` は、自分で定義した関数と名前がぶつかるときに使う。
- `Data.Map` は、`filter` や `null` のように、`Prelude` と同じ名前の関数をたくさんエクスポートしている。そのままインポートして `filter` を呼ぶと、どちらの `filter` か決められず、エラーになる。

```haskell
ghci> import Data.Map
ghci> filter even [1,2,3]
（エラー。Ambiguous occurrence ‘filter’. Data.Map.filter か Prelude.filter か決められない）
```

- 修飾付きインポートにすると、`Data.Map` の `filter` は `Data.Map.filter` と書かなければ呼べなくなる。ただの `filter` は、これまでどおり `Prelude` の `filter` を指す。
- 毎回 `Data.Map.` と書くのは長いので、`as` で短い名前を付ける。

<details>
<summary><code>M.filter</code> の <code>.</code> と、関数合成の <code>.</code> の見分け方（原著外の補足）</summary>

5.7 節の関数合成も `.` を使う。見分けるのは、大文字と空白である。

| 書き方 | 意味 |
|---|---|
| `M.filter` | モジュール `M` の `filter`。大文字で始まる名前の直後に、空白なしで `.` が続く |
| `length . nub` | `length` と `nub` の合成。`.` の両側に空白を入れて書く |

- 第 2 章で見たとおり、大文字で始まる名前は型のためのものだった。モジュール名も大文字で始まる。関数名は小文字で始まるので、`M.filter` の `M` が関数でないことは、見た目でわかる。
- 空白を入れずに `length.nub` と書いても関数合成として動くが、読みにくい。関数合成では空白を入れるのがふつうである。

</details>

## 関数を探す

- 標準ライブラリのリファレンスを眺めて、どんなモジュールや関数があるかを見て回るのは、よい勉強になる。モジュールのソースコードも読める。
- 関数を探すときは、Hoogle（Haskell の検索エンジン）を使う。関数名、モジュール名のほか、型シグネチャでも検索できる。

<details>
<summary>型で検索できるのは、型が関数の説明になっているから（原著外の補足）</summary>

5.3 節で、「関数の型を見るだけで、何をする関数かがわかることが多い」と書いた。Hoogle は、それを逆向きに使う。ほしい関数の型を書いて、関数を探す。

| 検索する型 | 見つかる関数 |
|---|---|
| `(a -> Bool) -> [a] -> [a]` | `filter`、`takeWhile` など |
| `[a] -> Int` | `length` |
| `Eq a => [a] -> [a]` | `nub` |

Ruby のメソッドは型を宣言しないので、この探し方はできない。名前で探すか、`[1, 2].methods` で一覧を見る。

</details>

## Ruby との違い

<details>
<summary>Ruby の require と、Haskell の import（原著外の補足）</summary>

Ruby の `require` は、ファイルを読み込んで実行する。Haskell の `import` は、モジュールがエクスポートしている名前を、使えるようにする。

```ruby
require "set"            # 標準ライブラリのファイルを読み込む
require_relative "geo"   # 自分のファイルを読み込む

Set.new([1, 1, 2]).size   # => 2
```

| | Ruby | Haskell |
|---|---|---|
| 読み込む | `require`、`require_relative` | `import` |
| 何もしなくても使えるもの | 組み込みクラス（`Array`、`String` など） | `Prelude` |
| 読み込んだものの呼び方 | `Set.new`、`Math.sqrt` のように、いつもクラス名やモジュール名を付ける | そのまま `nub` と呼ぶ。`qualified` にしたときだけ `M.filter` |
| 一部だけ読み込む | できない。ファイルを丸ごと読み込む | `import Data.List (nub, sort)` |
| 名前の衝突を避ける | クラスやモジュールが名前空間になる | `hiding`、`qualified` |
| 書く場所 | どこでもよい。実行されたときに読み込む | ファイルの先頭 |

- Ruby では、`filter` のような名前がぶつかることは少ない。メソッドはオブジェクトのものなので、`[1, 2].filter` と `{a: 1}.filter` は、レシーバのクラスで区別される。
- Haskell の関数は、どのオブジェクトにも属さない（1.1 節）。だから、リスト用の `filter` と `Map` 用の `filter` を区別するには、モジュール名を付けるしかない。`M.filter` の `M.` は、Ruby でレシーバが果たしている役割を、名前で果たしている。
- `Data.List` の `nub` は、Ruby の `uniq` に当たる。`numUniques` は `xs.uniq.size` と書ける。

</details>
