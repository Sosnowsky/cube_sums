available_pieces::Vector{PieceWithCount} = []
placements::Vector{Vector{Tuple{Tuple{Int, Int, Int}, Tuple{Int, Int, Int}}}} = []

push!(available_pieces, PieceWithCount(Piece(1, 3, 6, 1), 6))
push!(available_pieces, PieceWithCount(Piece(1, 3, 4, 2), 6))
push!(available_pieces, PieceWithCount(Piece(1, 2, 5, 3), 6))
push!(available_pieces, PieceWithCount(Piece(2, 2, 4, 4), 6))
push!(available_pieces, PieceWithCount(Piece(1, 1, 1, 5), 7))

not_placed = ((0, 0, 0), (0, 0, 0))
push!(placements, fill(not_placed, 6))
push!(placements, fill(not_placed, 6))
push!(placements, fill(not_placed, 6))
push!(placements, fill(not_placed, 6))
push!(placements, fill(not_placed, 7))

export available_pieces