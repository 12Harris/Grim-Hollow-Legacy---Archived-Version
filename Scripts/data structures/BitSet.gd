class_name BitSet
extends RefCounted

## Represents a set that saves its elements using efficient bit manipulation

var _bits := PackedByteArray()

func _init():
	_bits.resize(Config.SET_ARRAY_SIZE)   # alles 0
	
func insert(e:int) -> void:
	assert(_bits != null)
	assert(e <= Config.SET_MAX_ELEMENT)
	
	var subArrayIndex = getSubArrayIndex(e)
	var mask = getBitMask(e)
	_bits[subArrayIndex] |= mask;
	
	assert(contains(e));

func contains(e:int):
	assert(e <= Config.SET_MAX_ELEMENT);
	
	var containsElement := false
	var isEmpty:= isEmpty()
	
	if !isEmpty:
		var subArrayIndex = getSubArrayIndex(e)
		var mask = getBitMask(e)
		containsElement = (_bits[subArrayIndex] & mask) != 0
	
	return containsElement	

func remove(e:int):
	assert(_bits != null);
	assert(e <= Config.SET_MAX_ELEMENT);
	
	var subArrayIndex := getSubArrayIndex(e)
	var mask := getBitMask(e)
	_bits[subArrayIndex] &= ~mask
	
	assert(!contains(e))
	
func print(file:FileAccess):
	
	assert(file != null)
	var isFirstElement := true
	file.store_string("{");
	
	for i in range(0,Config.SET_ARRAY_SIZE):
		if _bits[i] != 0:
			for j in range(0,Config.SET_BITS_PER_ENTRY):
				var bit = (_bits[i] >> j) & 1
				if bit:
					var e := j + (i * Config.SET_BITS_PER_ENTRY)
					if isFirstElement:
						file.store_string(str(e))
					else:
						file.store_string(","+ str(e))
					isFirstElement = false
	file.store_string("}")

func removeAllElems():
	assert(_bits != null)
	
	for i in range(0, Config.SET_ARRAY_SIZE):
		_bits[i] = 0
	
	assert(isEmpty())
	
func isEmpty()->bool:
	var empty := true
	var i:= 0
	while empty && i < Config.SET_ARRAY_SIZE:
		if _bits[i] != 0:
			empty = false
		else:
			i+=1
	return empty
	
func copy() -> BitSet:
	
	var result:=BitSet.new()
	
	for i in range(0, Config.SET_ARRAY_SIZE):
		result.setSubArrayValue(i, _bits[i])
	
	assert(set_equals(result, self))

	return result

func cardinality() -> int:
	var cardinality := 0
	for i in range(0, Config.SET_ARRAY_SIZE):
		if _bits[i] != 0:
			for j in range(0, Config.SET_BITS_PER_ENTRY):
				cardinality += (_bits[i] >> j) & 1
	return cardinality;

func sum() -> int:
	var sum := 0
	for i in range(0, Config.SET_ARRAY_SIZE):
		if _bits[i] != 0:
			for j in range(0, Config.SET_BITS_PER_ENTRY):
				var bit = (_bits[i] >> j) & 1
				sum += bit * j + i * Config.SET_BITS_PER_ENTRY* bit
	return sum

func min() -> Vector2:
	var minFound := 0
	var min:=0
	var i:=0
	while !minFound && i < Config.SET_ARRAY_SIZE:
		if _bits[i] != 0:
			var bitIndex:=0
			while !minFound && bitIndex < Config.SET_BITS_PER_ENTRY:
				minFound = (_bits[i] >> bitIndex) & 1
				if minFound:
					min = i * Config.SET_BITS_PER_ENTRY + bitIndex
				bitIndex += 1
		i += 1
	return Vector2(minFound, min)

func max() -> Vector2:
	var maxFound := 0
	var max:=0
	var i:=Config.SET_ARRAY_SIZE-1
	while !maxFound && i >= 0:
		if _bits[i] != 0:
			var bitIndex:=Config.SET_BITS_PER_ENTRY-1
			while !maxFound && bitIndex >= 0:
				maxFound = (_bits[i] >> bitIndex) & 1
				if maxFound:
					max = i * Config.SET_BITS_PER_ENTRY + bitIndex
				bitIndex -= 1
		i -= 1
	return Vector2(maxFound, max)

func set_partition() -> Dictionary:
	
	var copy := copy()
	var cardinality = cardinality();
	var sumA :=sum()
	var sumB := 0;
	var b:= BitSet.new()
	var c:= BitSet.new()
	
	for i in range(0, cardinality):
		var set_min = copy.min()
		var minElement = 0
		if set_min.x == 1:
			minElement = set_min.y
		
		#2. Teilbedingung : copyA hat als einziges Element die 0 und b hat kein Element
		if sumB < sumA || copy.cardinality() > b.cardinality():
			b.insert(minElement)
			copy.remove(minElement)
			sumB += minElement
			
		#Solange sumA groesser als 0 ist, bekommt c die verbleibenden Elemente von copyA
		elif sumA > 0:
			c.insert(minElement);
			copy.remove(minElement);
		
		sumA -= minElement
	
	var maxB := b.max()
	var minC := c.min()
	assert(b.isEmpty() || c.isEmpty() || maxB.y < minC.y)
	
	assert(sumB >= c.sum())
	
	var temp := set_intersection(b,c)
	assert(temp.isEmpty())
	
	temp = set_union(b, c);
	assert(set_equals(temp, self))
	
	return {"b":b, "c":c}


func isSubset(other:BitSet) -> bool:
	var subset := true
	var i:= 0
	while subset && i < Config.SET_ARRAY_SIZE:
		subset = (_bits[i] & ~other.getSubArrayValue(i)) == 0
		i += 1
	return subset

func set_equals(a:BitSet, b:BitSet) ->bool:
	var equal := true
	var i:=0
	while equal && i < Config.SET_ARRAY_SIZE:
		equal = a.getSubArrayValue(i) == b.getSubArrayValue(i)
		i += 1
	return equal

func set_union(a:BitSet, b:BitSet) -> BitSet:
	var result:= BitSet.new()
	for i in range(0, Config.SET_ARRAY_SIZE):
		result.setSubArrayValue(i, a.getSubArrayValue(i) | b.getSubArrayValue(i))
	
	assert(a.isSubset(result));
	assert(b.isSubset(result));
	
	return result
	
func set_intersection(a:BitSet, b:BitSet) -> BitSet:
	var result:=BitSet.new()
	for i in range(0, Config.SET_ARRAY_SIZE):
		result.setSubArrayValue(i, a.getSubArrayValue(i) & b.getSubArrayValue(i))
	
	assert(result.isSubset(a));
	assert(result.isSubset(b));
	
	return result

func set_difference(a:BitSet, b:BitSet) -> BitSet:
	var result:=BitSet.new()
	for i in range(0, Config.SET_ARRAY_SIZE):
		result.setSubArrayValue(i, a.getSubArrayValue(i) &  ~b.getSubArrayValue(i))
	
	assert(result.isSubset(a))
	var temp:=set_intersection(b,result)
	assert(temp.isEmpty());
	return result	
		
func set_symmetricDifference(a:BitSet, b:BitSet) -> BitSet:
	var result:=BitSet.new()
	for i in range(0, Config.SET_ARRAY_SIZE):
		result.setSubArrayValue(i, a.getSubArrayValue(i) ^b.getSubArrayValue(i))
	
	var temp1:=set_union(a,b)
	assert(result.isSubset(temp1))
	
	temp1.removeAllElems()
	temp1 = set_intersection(a,b)
	var temp2 := set_intersection(result, temp1)
	assert(temp2.isEmpty())
	return result
	
func getBitMask(e:int) -> int:
	return 1 << (e % Config.SET_BITS_PER_ENTRY)

func getSubArrayIndex(e:int) -> int:
	return e / Config.SET_BITS_PER_ENTRY

func setSubArrayValue(index:int, value:int) ->void:
	assert(index < Config.SET_ARRAY_SIZE);
	_bits[index] = value

func getSubArrayValue(index:int) ->int:
	assert(index < Config.SET_ARRAY_SIZE);
	return _bits[index]

# in BitSet.gd
func to_array() -> Array:
	var result := []
	for i in Config.SET_MAX_ELEMENT + 1:
		if contains(i):
			result.append(i)
	return result

func from_array(arr: Array) -> void:
	removeAllElems()
	for i in arr:
		insert(int(i))  
