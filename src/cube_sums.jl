module cube_sums

struct Piece 
    x::Int
    y::Int
    z::Int
    id::Int
end

mutable struct PieceWithCount
    piece::Piece
    count::Int
end

struct PlacedPiece 
    piece::Piece
    position::Tuple{Int, Int, Int} # By convention, the minimum x, y, z coordinates of the piece
    rotation::Tuple{Int, Int, Int} # A permutation (sx, sy, sz) of (1, 2, 3), indicating a rotation x->sx, y->sy, z->sz
end

const Cell = UInt16

function place_piece!(occupancy_matrix::Array{Cell,3}, piece::Piece, position::Tuple{Int, Int, Int}, rotation::Tuple{Int, Int, Int})   
    # Place a piece at the given position with the given rotation. Return true if successful, false if not placeable.
    x, y, z = position
    sx, sy, sz = rotation
    dims = (piece.x, piece.y, piece.z)
    dx, dy, dz = (dims[sx], dims[sy], dims[sz])
    nx, ny, nz = size(occupancy_matrix)
    x2 = x + dx - 1
    y2 = y + dy - 1
    z2 = z + dz - 1
    if x2 > nx || y2 > ny || z2 > nz
        return false
    end
    @inbounds begin
        # Check occupancy without allocating
        for xi in x:x2, yi in y:y2, zi in z:z2
            if occupancy_matrix[xi, yi, zi] != Cell(0)
                return false
            end
        end
        # Fill
        id = Cell(piece.id)
        for xi in x:x2, yi in y:y2, zi in z:z2
            occupancy_matrix[xi, yi, zi] = id
        end
    end
    return true
end

function erase_piece!(occupancy_matrix::Array{Cell,3},
                      position::NTuple{3,Int}, dims::NTuple{3,Int})
    x, y, z = position
    dx, dy, dz = dims
    x2 = x + dx - 1
    y2 = y + dy - 1
    z2 = z + dz - 1
    @inbounds for xi in x:x2, yi in y:y2, zi in z:z2
        occupancy_matrix[xi, yi, zi] = Cell(0)
    end
end

function find_lowest_available_position(occupancy_matrix::Array{T, 3}) where T
    for x in 1:size(occupancy_matrix, 1)
        for y in 1:size(occupancy_matrix, 2)
            for z in 1:size(occupancy_matrix, 3)
                if occupancy_matrix[x, y, z] == 0
                    return (x, y, z)  # Return the first unoccupied position
                end
            end
        end
    end
    return nothing  # Return `nothing` if no available position is found
end

function is_it_fillable(occupancy_matrix::Array{T, 3}, available_pieces::Vector{PieceWithCount}, placed_pieces::Vector{PlacedPiece}) where T
    # Check if the current occupancy matrix can still be filled
    # Placeholder implementation: always return true for now
    next_position = find_lowest_available_position(occupancy_matrix)
    global counter
    if next_position === nothing
        return true  # No available position left
    end

    for i in eachindex(available_pieces)
        count = available_pieces[i].count
        if count > 0
            available_pieces[i].count -= 1
            piece = available_pieces[i].piece
            for rotation in [(1, 2, 3), (1, 3, 2), (2, 1, 3), (2, 3, 1), (3, 1, 2), (3, 2, 1)]
                if place_piece!(occupancy_matrix, piece, next_position, rotation)
                    push!(placed_pieces, PlacedPiece(piece, next_position, rotation))
                    if is_it_fillable(occupancy_matrix, available_pieces, placed_pieces)
                        return true
                    end
                    # Backtrack
                    pop!(placed_pieces)
                    x, y, z = next_position
                    sx, sy, sz = rotation
                    piece_dims = (piece.x, piece.y, piece.z)
                    permuted_dims = (piece_dims[sx], piece_dims[sy], piece_dims[sz])
                    range_x = x:(x + permuted_dims[1] - 1)
                    range_y = y:(y + permuted_dims[2] - 1)
                    range_z = z:(z + permuted_dims[3] - 1)
                    occupancy_matrix[range_x, range_y, range_z] .= 0
                end
            end
            # Reinsert the piece for backtracking
            available_pieces[i].count += 1
        end
    end
    counter += 1
    if counter % (1000 * 1000) === 0
        println(counter)
    end
    return false
end


placed_pieces::Vector{PlacedPiece} = []

i=0
counter = 0
include("space_physics_cube.jl")

function total_volume(pieces::Vector{PieceWithCount})
    return sum(piecewc -> piecewc.piece.x * piecewc.piece.y * piecewc.piece.z * piecewc.count, pieces)
end

println("Total volume of available pieces: ", total_volume(available_pieces))

occupancy_matrix = zeros(Cell, 7, 7, 7)

# Force a 1x1x1 piece at 4,4,4

#occupancy_matrix[4, 4, 4] = 5
#available_pieces[5].count -= 1
#push!(placed_pieces, PlacedPiece(available_pieces[5].piece, (4, 4, 4), (1, 2, 3)))

if is_it_fillable(occupancy_matrix, available_pieces, placed_pieces)
    println("The cube can be completely filled with the given pieces.")
    println(occupancy_matrix)
    for placed_piece in placed_pieces
        println("Placed piece ID ", placed_piece.piece.id, " at position ", placed_piece.position, " with rotation ", placed_piece.rotation)
    end 
end

println("Counter ", counter)



end # module cube_sums
