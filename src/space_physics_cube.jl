available_pieces::Vector{Piece} = []

for j in 1:6
    global i
    push!(available_pieces, Piece(1, 3, 6, i))
    i += 1
end

for j in 1:6
    global i
    push!(available_pieces, Piece(1, 3, 4, i))
    i += 1
end

for j in 1:6
    global i
    push!(available_pieces, Piece(1, 2, 5, i))
    i += 1
end

for j in 1:6
    global i
    push!(available_pieces, Piece(2, 2, 4, i))
    i += 1
end

for j in 1:7
    global i
    push!(available_pieces, Piece(1, 1, 1, i))
    i += 1
end

export available_pieces