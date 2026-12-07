defmodule Day6 do
  def parse(path) do
    File.stream!(path)
    |> Enum.map(&String.trim/1)
    |> Enum.map(&parse_line/1)
  end

def parse_line(line) do
  parts = String.split(line, "-")
  from = String.to_integer(List.first(parts))
  to = parts
  |> Enum.at(1)
  |> String.split(",")
  |> Enum.map(&String.to_integer/1)

  {from, to}
end

def add_connection(acc, from, to) do
  acc = Map.put(acc, from, MapSet.put(Map.get(acc, from, MapSet.new()), to))
  acc = Map.put(acc, to, MapSet.put(Map.get(acc, to, MapSet.new()), from))
  acc
end

def connect(acc, connections) do
  {from, to} = connections
  acc = Enum.reduce(to, acc, fn t, acc -> add_connection(acc, from, t) end)
end

# Depth first search, i.e. very slow on big grids
# def distance(visited, id, dist, grid) do
#   if Map.get(visited, id, 100000) < dist do
#     visited
#   else
#     visited = Map.put(visited, id, dist)

#     to = Map.get(grid, id)
#     visited = Enum.reduce(to, visited, fn next, vis -> distance(vis, next, dist+1, grid) end)
#   end
# end

def distance(id, grid) do
  bfs(:queue.in(id, :queue.new()), %{id => 0}, grid)
end

defp bfs(queue, distances, grid) do
  case :queue.out(queue) do
    {:empty, _queue} ->
      distances

    {{:value, id}, queue} ->
      next_distance = distances[id] + 1
      neighbors = Map.get(grid, id, MapSet.new())

      {queue, distances} =
        Enum.reduce(neighbors, {queue, distances}, fn next, {q, dists} ->
          if Map.has_key?(dists, next) do
            {q, dists}
          else
            {:queue.in(next, q), Map.put(dists, next, next_distance)}
          end
        end)

      bfs(queue, distances, grid)
  end
end

def square_up(grid) do
  first_corner = grid
  |> Enum.filter(fn {_id, conn} -> MapSet.size(conn) == 2 end)
  |> Enum.map(fn {id, _conn} -> id end)
  |> List.first()

  distance = distance(first_corner, grid)
  # IO.inspect(distance)

  # Inititalize square
  square = Map.new()
  square = Map.put(square, first_corner, {0, 0})
  first_after_corner = distance
  |> Enum.filter(fn {_id, dist} -> dist == 1 end)
  |> Enum.map(fn {id, _dist} -> id end)
  square = Map.put(square, Enum.at(first_after_corner, 0), {1, 0})
  square = Map.put(square, Enum.at(first_after_corner, 1), {0, 1})

  square = distance
  |> Enum.filter(fn {_id, dist} -> dist >= 2 end)
  |> Enum.to_list()
  |> Enum.sort_by(&elem(&1, 1))
  |> Enum.reduce(square, fn {id, _dist}, sq -> add_to_square(sq, id, grid) end)

  square
end

def next_coord([{x, 0}]) when x != 0, do: {x + 1, 0}
def next_coord([{0, y}]) when y != 0, do: {0, y + 1}
def next_coord([{x1, y1}, {x2, y2}]), do: {max(x1, x2), max(y1, y2)}

def add_to_square(square, id, grid) do
  conn = Enum.to_list(Map.get(grid, id))

  coords_in_square = square
  |> Map.take(conn)
  |> Map.values()

  square = Map.put(square, id, next_coord(coords_in_square))
  square
end

def part1(connections) do
  grid = Enum.reduce(connections, Map.new(), fn conn, acc -> connect(acc, conn) end)
  square = square_up(grid)

  size = square
  |> Map.values()
  |> Enum.map(fn {x, y} -> x end)
  |> Enum.max()

  middle_coord = {size/2, size/2}
  middle_id = square
  |> Enum.filter(fn {_id, coord} -> coord == middle_coord end)
  |> Enum.map(fn {id, _coord} -> id end)
  |> List.first()
end

def get_transform_coeffs([pair_a, pair_b, pair_c]) do
  pairs = [pair_a, pair_b, pair_c]

  matrix = pairs
  |> Enum.map(fn {{x, y}, _prime} -> [x, y, 1] end)

  x_primes = Enum.map(pairs, fn {_point, {x_prime, _y_prime}} -> x_prime end)
  y_primes = Enum.map(pairs, fn {_point, {_x_prime, y_prime}} -> y_prime end)

  {a, b, c} = solve3(matrix, x_primes)
  {d, e, f} = solve3(matrix, y_primes)

  {a, b, c, d, e, f}
end

def transform({a, b, c, d, e, f}, {x, y}) do
  {a*x + b*y + c, d*x + e*y + f}
end

def solve3(matrix, rhs) do
  denominator = det3(matrix)

  values =
    for column <- 0..2 do
      numerator = matrix
      |> Enum.with_index()
      |> Enum.map(fn {row, row_index} ->
        List.replace_at(row, column, Enum.at(rhs, row_index))
      end)
      |> det3()

      numerator / denominator
    end

  List.to_tuple(values)
end

def det3([
  [a, b, c],
  [d, e, f],
  [g, h, i]
]) do
  a * (e*i - f*h) -
    b * (d*i - f*g) +
    c * (d*h - e*g)
end

def part2(connections, known_coordinates, final_id) do
  grid = Enum.reduce(connections, Map.new(), fn conn, acc -> connect(acc, conn) end)
  square = square_up(grid)

  pairs = [
    {Map.get(square, 1), Enum.at(known_coordinates, 0)},
    {Map.get(square, 2), Enum.at(known_coordinates, 1)},
    {Map.get(square, 3), Enum.at(known_coordinates, 2)}
  ]
  scaling = get_transform_coeffs(pairs)

  transformed_square = Map.new(square, fn {id, coord} ->
    {id, transform(scaling, coord)}
  end)
  # IO.inspect(transformed_square)

  Map.get(transformed_square, final_id)
end

def solve(path, known_coordinates, final_id) do
  values = parse(path)
  # IO.inspect(values)

  answers = {
    part1(values),
    part2(values, known_coordinates, final_id)
  }

  IO.inspect(answers)
end
end

Day6.solve("smallInput.txt", [{11, 20}, {10, 22}, {12, 20}], 7)
Day6.solve("input.txt", [{47, 30}, {29, 59}, {56, 35}], 2026)
