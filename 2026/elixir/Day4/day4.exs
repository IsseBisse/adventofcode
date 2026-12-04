defmodule Day4 do
  def parse(path) do
    File.stream!(path)
    |> Enum.map(&String.trim/1)
  end

def string_with_skip(string, n) do
  groups =
    string
    |> String.graphemes()
    |> Enum.with_index()
    |> Enum.group_by(
      fn {_char, i} -> rem(i, n) end,
      fn {char, _i} -> char end
    )

  for i <- 0..(n - 1) do
    groups |> Map.get(i, []) |> Enum.join()
  end
end

def all_equal_except_question?(string) do
  case string |> String.graphemes() |> Enum.reject(&(&1 == "?")) do
    [] -> true
    [first | rest] -> Enum.all?(rest, &(&1 == first))
  end
end

def shortest_pattern(line, length) do
  repeating = string_with_skip(line, length)
    |> Enum.all?(&all_equal_except_question?/1)

  case repeating do
    true -> length
    false -> shortest_pattern(line, length+1)
  end
end

def part1(lines) do
  lines
  |> Enum.map(fn line -> shortest_pattern(line, 1) end)
  |> Enum.sum()
end


def part2(lines) do
  concat = lines
  |>  Enum.join("")
  # IO.inspect(concat)

  shortest_pattern(concat, 1)
end

def solve(path) do
  values = parse(path)
  # IO.inspect(values)

  answers = {
    part1(values),
    part2(values)
  }

  IO.inspect(answers)
end
end

Day4.solve("smallInput.txt")
Day4.solve("smallInput2.txt")
Day4.solve("input.txt")
