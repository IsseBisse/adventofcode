defmodule Day3 do
  def parse(path) do
    File.stream!(path)
    |> Stream.map(&String.trim/1)
    |> Enum.with_index()
    |> Enum.reduce(%{:rows => %{}, :cols => %{}}, fn {line, y}, acc ->
      line
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.reduce(acc, fn
        {"#", x}, acc ->
          %{
            acc
            | :rows => Map.update(acc.rows, y, MapSet.new([x]), &MapSet.put(&1, x)),
              :cols => Map.update(acc.cols, x, MapSet.new([y]), &MapSet.put(&1, y))
          }
        _, acc -> acc
      end)
    end)
  end

# def num_top_right(top_left, grid) do
#   {row, left_col} = top_left

#   Map.get(grid.rows, row, %{})
#   |> Enum.filter(fn right_col -> right_col > left_col end)
#   |> Enum.map(fn right_col -> num_bottom_right(top_left, right_col, grid) end)
#   |> Enum.sum()
# end

# def num_bottom_right(top_left, right_col, grid) do
#   {top_row, left_col} = top_left
#   Map.get(grid.cols, right_col, %{})
#   |> Enum.filter(fn bottom_row -> bottom_row > top_row end) # Inverse y-axis
#   |> Enum.map(fn row -> num_bottom_left(left_col, {row, right_col}, grid) end)
#   |> Enum.sum()
# end

# def num_bottom_left(left_top_col, bottom_right, grid) do
#   {bottom_row, right_col} = bottom_right
#   Map.get(grid.rows, bottom_row, %{})
#   |> Enum.count(fn left_bottom_col -> left_bottom_col == left_top_col end)
# end

def num_top_right(top_left, grid) do
  {x_left, y_top} = top_left

  Map.get(grid.rows, y_top, MapSet.new([]))
  |> Enum.filter(fn x_right -> x_right > x_left end)
  |> Enum.map(fn x_right -> has_square(top_left, x_right - x_left, grid) end)
  |> Enum.sum()
end

def has_square(top_left, size, grid) do
  {x_left, y_top} = top_left
  y_bottom = y_top + size # Inverted x-axis
  x_right = x_left + size

  top_xs = Map.get(grid.rows, y_top, MapSet.new([]))
  bottom_xs = Map.get(grid.rows, y_bottom, MapSet.new([]))

  is_square = MapSet.member?(top_xs, x_left) &&
  MapSet.member?(top_xs, x_right) &&
  MapSet.member?(bottom_xs, x_left) &&
  MapSet.member?(bottom_xs, x_right)
  if is_square, do: 1, else: 0
end

def num_squares(coord, grid) do
  num_top_right(coord, grid)
end

def part1(grid) do
  coords = for {y, xs} <- grid.rows,
    x <- xs do
    {x, y}
  end

  # IO.inspect(coords)

  coords
  |> Enum.map(fn c -> num_squares(c, grid) end)
  |> Enum.sum()
end

def num_rotated_top_right(top_left, coords) do
  {x_left, y_top} = top_left

  coords
  |> Enum.filter(fn {x, y} -> y > y_top && x >= x_left end)
  |> Enum.map(fn {x, y} -> has_rotated_square(top_left, {x-x_left, y-y_top}, MapSet.new(coords)) end)
  |> Enum.sum()
end

def vector_add(first, second) do
  {x_f, y_f} = first
  {x_s, y_s} = second
  {x_f + x_s, y_f + y_s}
end

def rotate90(vector) do
  {x, y} = vector
  {y, -x}
end

def has_rotated_square(top_left, vector, coords) do
  {x_diff, y_diff} = vector
  top_right = vector_add(top_left, vector)
  bottom_right = vector_add(top_right, rotate90(vector))
  bottom_left = vector_add(bottom_right, rotate90(rotate90(vector)))

  is_square = MapSet.member?(coords, top_left) &&
  MapSet.member?(coords, top_right) &&
  MapSet.member?(coords, bottom_left) &&
  MapSet.member?(coords, bottom_right)

  if is_square, do: 1, else: 0
end

def num_rotated_squares(coord, coords) do
  num_rotated_top_right(coord, coords)
end

def part2(grid) do
  coords = for {y, xs} <- grid.rows,
    x <- xs do
    {x, y}
  end

  coords
  |> Enum.map(fn c -> num_rotated_squares(c, coords) end)
  |> Enum.sum()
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

Day3.solve("smallInput.txt")
Day3.solve("input.txt")
