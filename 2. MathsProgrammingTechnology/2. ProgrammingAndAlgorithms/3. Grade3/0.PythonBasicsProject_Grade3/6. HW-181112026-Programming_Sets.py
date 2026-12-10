# Set Operations - Examples - Union, Intersection, Difference, Complement etc. 

Set_A = {1, 2, 3, 4, 5} # Set A
Set_B = {4, 5, 6, 7, 8} # Set B
print(type(Set_A))
print(type(Set_B))

# print(Set_A + Set_B)
print(Set_A.union(Set_B)) # Set A union Set B

print(Set_A.intersection(Set_B)) # Set A intersection Set B

print(Set_A - Set_B) # Set A - Set B
print(Set_A.difference(Set_B))
print(Set_A.difference(Set_A.intersection(Set_B)))

print(Set_A.difference(Set_A.union(Set_B))) # This should be the null set ? - shown as set()
print(Set_A - (Set_A.union(Set_B))) # 

# print(Set_A.compliment) # For this we need to know the universal set first

Set_Univ = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9}
Set_A_Complement = Set_Univ - Set_A; 
print(Set_A_Complement)

print(set([1,2,3]))  # the initialize function for set class takes an iterable and creates a Set object
print(set({1,2,3}))


print("-"*50)
# -------------------------------------------------------------