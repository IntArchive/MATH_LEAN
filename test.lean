/- Proof Problem is 
 Assumption:
Assumption 1: $A$ is a square matrix.
Problem: 
Show that $ \sigma(A) = \sigma\left(A^T\right)$ where $A^T$ is the transpose matrix of $A$. 
-/ 
/-Solution is 
 The matrix $(A - \lambda I)^{T}$ is the same as the matrix $\left(A^{T} - \lambda I\right)$ , since the identity matrix is symmetric. Thus: $$\det\left(A^{T} - \lambda I\right) = \det\left((A - \lambda I)^{T}\right)  = \det (A - \lambda I)$$ From this it is obvious that the eigenvalues are the same for both $A$ and $A^{T}$ . -/ 
import Mathlib
import Aesop

set_option maxHeartbeats 0

open BigOperators Real Nat Topology Rat

    theorem eigenvalues_transpose {R : Type*} [CommRing R] {n : ℕ} (A : Matrix (Fin n) (Fin n) R) :
    (Matrix.charpoly A) = (Matrix.charpoly (A.transpose)) := by sorry
