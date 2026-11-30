defmodule Template do
  def parse(path) do
    File.stream!(path)
    |> Stream.map(&String.trim/1)
    |> Enum.map(fn
      "R" <> steps -> {:add, String.to_integer(steps)}
      "L" <> steps -> {:subtract, String.to_integer(steps)}
    end)
  end

def part1(values) do
end

def part2(values) do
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

Template.solve("smallInput.txt")
Template.solve("input.txt")
