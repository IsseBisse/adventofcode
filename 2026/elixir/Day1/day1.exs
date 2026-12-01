defmodule Day1 do
  def parse(path) do
    File.stream!(path)
    |> Stream.map(&String.trim/1)
    |> Enum.map(&String.to_integer/1)
  end

def part1(values) do
  top = Enum.frequencies(values)
  |> Enum.sort_by(fn {_k, v} -> v end, :desc)
  |> Enum.take(3)
  |> Enum.map(fn {first, _second} -> first end)
  |> Enum.reduce(1, fn elem, acc -> acc * elem end)
end

def part2(values) do
  top = Enum.frequencies(values)
  |> Enum.sort_by(fn {_k, v} -> v end)
  |> Enum.take(3)
  |> Enum.map(fn {first, _second} -> first end)
  |> Enum.reduce(1, fn elem, acc -> acc * elem end)
end

def solve(path) do
  values = parse(path)

  answers = {
    part1(values),
    part2(values)
  }

  IO.inspect(answers)
end
end

Day1.solve("smallInput.txt")
Day1.solve("input.txt")
