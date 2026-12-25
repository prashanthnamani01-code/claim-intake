numbers = [1, 2, 3, 4, 2, 5, 3, 6]

set1 = set(numbers.copy())

print(set1)

print(len(numbers))

print(numbers)

prev_num = []

for i in numbers:
    
    for j in numbers:
        if(i == j):
            print(i)
            
            
            