module cube_sums

struct Piece 
    x::Int
    y::Int
    z::Int
    id::Int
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

function is_it_fillable(A::Array{Cell,3}, pieces::Vector{Piece}, placed::Vector{PlacedPiece})
    used = falses(length(pieces))                 # mark used pieces
    # Try larger pieces first (reduces branching)
    order = sortperm(pieces; by = p -> -(p.x*p.y*p.z))
    # Precompute unique rotations (avoid duplicate permutations when dims have equal sides)
    rotations = [(1, 2, 3), (1, 3, 2), (2, 1, 3), (2, 3, 1), (3, 1, 2), (3, 2, 1)]
    return search!(A, pieces, rotations, used, order, placed)
end

function search!(occupancy_matrix::Array{Cell,3}, pieces, rotations, used::BitVector,
                 order::Vector{Int}, placed::Vector{PlacedPiece})::Bool
    pos = find_lowest_available_position(occupancy_matrix)
    pos === nothing && return true
    for idx in order
        if used[idx]; continue; end
        piece = pieces[idx]
        for rd in rotations  # rd.dims::NTuple{3,Int}, rd.rot::NTuple{3,Int}
            if place_piece!(occupancy_matrix, piece, pos, rd)
                push!(placed, PlacedPiece(piece, pos, rd))
                used[idx] = true
                if search!(occupancy_matrix, pieces, rotations, used, order, placed)
                    return true
                end
                used[idx] = false
                pop!(placed)
                erase_piece!(occupancy_matrix, pos, rd)
            end
        end
    end
    return false
end


placed_pieces = PlacedPiece[]
i=0
include("space_physics_cube.jl")

function total_volume(pieces::Vector{Piece})
    return sum(piece -> piece.x * piece.y * piece.z, pieces)
end

println("Total volume of available pieces: ", total_volume(available_pieces))

# Try to place a 1x1x1 in the middle

occupancy_matrix = fill(Cell(0), 5, 5, 5)
#piece = popat!(available_pieces, 25)
#push!(placed_pieces, PlacedPiece(piece, (4, 4, 4), (1, 2, 3)))
#place_piece!(occupancy_matrix, available_pieces[25], (4, 4, 4), (1, 2, 3))

if is_it_fillable(occupancy_matrix, available_pieces, placed_pieces)
    println("The cube can be completely filled with the given pieces.")
    println(occupancy_matrix)
    for placed_piece in placed_pieces
        println("Placed piece ID ", placed_piece.piece.id, " at position ", placed_piece.position, " with rotation ", placed_piece.rotation)
    end 
end



end # module cube_sums
