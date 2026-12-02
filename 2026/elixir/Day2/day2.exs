defmodule Day2 do
  def parse(path) do
    File.stream!(path)
    |> Stream.map(&String.trim/1)
    |> Enum.flat_map(&String.graphemes/1)
  end

def distance_map() do
  chars = String.graphemes("roygbv")
  indexed = Enum.with_index(chars)
  n = length(chars)

  Map.new(indexed, fn {from, i} ->
    row =
      Map.new(indexed, fn {to, j} ->
        distance = rem(j - i + n, n)
        {to, if(distance == 0, do: n, else: distance)}
      end)

    {from, row}
  end)
end

def part1(values) do
  distances = distance_map()

  ["r" | values]
  |> Enum.chunk_every(2, 1, :discard)
  |> Enum.reduce(0, fn [a, b], total ->
    total + distances[a][b]
  end)
end

def best_program(cur, available) do
  next = distance_map()[cur]
  |> Enum.sort_by(fn {_key, value} -> value end, :desc)
  |> Enum.find(fn {key, _value} -> Map.get(available, key, 0) > 0 end)

  case next do
    nil -> []
    {key, _value} ->
      next_available = Map.update!(available, key, &(&1 - 1))
      [key | best_program(key, next_available)]
  end
end

def part2(values) do
  available = Enum.frequencies(values)
  program = best_program("r", available)
  part1(program)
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

Day2.solve("smallInput.txt")
Day2.solve("input.txt")
