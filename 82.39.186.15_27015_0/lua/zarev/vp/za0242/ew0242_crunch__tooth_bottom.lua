-- oink.industries
-- lua source: lua/zarev/vp/za0242/ew0242_crunch__tooth_bottom.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[21] = f2i(r4)
		else
			K[21] = 0
		end
		if (not K[5]) then
		else
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = sqrt(r9)
			r11 = (r5 > 0.0)
			r12 = r6
			r13 = r5
			r5 = r9
			if r10 then
				r14 = rsq(r2)
				r2 = r14
			else
				r2 = 0
			end
			r14 = (r6 > 0.0)
			r6 = r2
			if (not r10) then
				r6 = 0
			end
			r2 = mn(0.0, r7)
			K[24] = r6
			if (not r10) then
				r12 = 0
			end
			K[15] = r12
			if r11 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r2 + (-0.0))
			r2 = clamp(r12, 0.0, 1.0)
			r12 = r8
			if r14 then
				r8 = rsq(r9)
				r13 = r8
			end
			if r10 then
				r8 = (r6 * D[8][1])
				K[19] = r8
			else
				K[19] = 0
			end
			if r10 then
				r8 = (r6 * D[9][1])
				K[15] = r8
			end
			if r10 then
				r10 = (r6 * D[10][1])
				K[24] = r10
			end
			if (not r11) then
				r12 = 0
			end
			K[25] = r12
			r10 = (r2 + r4)
			if (not r14) then
				r5 = 0
			end
			K[17] = r5
			if r11 then
				r5 = (r12 * D[8][2])
				K[16] = r5
			else
				K[16] = 0
			end
			if r11 then
				r5 = (r12 * D[9][2])
				K[11] = r5
			else
				K[11] = 0
			end
			if r11 then
				r11 = (r12 * D[10][2])
				K[25] = r11
			end
			if r14 then
				r11 = (r13 * D[8][3])
				K[14] = r11
			else
				K[14] = 0
			end
			if r14 then
				r11 = (r13 * D[9][3])
				K[10] = r11
			else
				K[10] = 0
			end
			if r14 then
				r14 = (r13 * D[10][3])
				K[17] = r14
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.ScaleAttr[4]
			r13 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r6 = (r13 * r13)
			r8 = (r6 * 0)
			r6 = (r8 * 0.5)
			r9 = (r6 * 0)
			r6 = (r8 * 0.5)
			r7 = (r6 * (-1))
			r6 = (r8 * 0.5)
			r8 = (r6 * 0)
			r6 = fma(r13, r1, r9)
			r1 = A.ScaleAttr[2]
			r9 = fma(r13, r11, r7)
			r11 = A.ScaleAttr[3]
			r7 = fma(r13, r12, r8)
			r12 = fma(r6, r14, r5)
			r5 = fma(r9, r14, r2)
			r2 = fma(r7, r14, r4)
			r4 = (r12 * D[4][1])
			r14 = (r12 * D[5][1])
			r7 = (r3 >= 0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = fma(r5, D[4][2], r4)
			r4 = (r12 * D[6][1])
			r12 = fma(r5, D[5][2], r14)
			r14 = fma(r9, (-0.80000001192092896), 0.80000001192092896)
			r6 = fma(r9, (-0.80000001192092896), 0.80000001192092896)
			r8 = fma(r2, D[4][3], r7)
			r7 = fma(r5, D[6][2], r4)
			r4 = fma(r2, D[5][3], r12)
			K[12] = (r8 + D[4][4])
			r8 = fma(r2, D[6][3], r7)
			K[9] = (r4 + D[5][4])
			r4 = (0.0 - W[17][1])
			r2 = (K[12] + r4)
			K[22] = (r8 + D[6][4])
			r8 = (0.0 - W[17][2])
			r4 = (K[9] + r8)
			r8 = (r2 * r2)
			r7 = (0.0 - W[17][3])
			r12 = (K[22] + r7)
			r7 = (r3 >= 0.11999999731779099)
			r5 = (r7 and 1.0 or 0.0)
			r7 = fma(r4, r4, r8)
			r8 = fma(r12, r12, r7)
			r7 = rsq(r8)
			r8 = (0.0 - r7)
			K[23] = (r2 * r8)
			r8 = (0.0 - r7)
			K[20] = (r4 * r8)
			r8 = fma(K[23], 0.10000000149011612, r2)
			r2 = fma(K[20], 0.10000000149011612, r4)
			r4 = (r8 * r8)
			r8 = (0.0 - r5)
			r13 = fma(r9, r8, r9)
			r8 = fma(r9, (-0.80000001192092896), 0.80000001192092896)
			r9 = fma(r2, r2, r4)
			r4 = (r3 + 0)
			r3 = (0.0 - r7)
			K[13] = (r12 * r3)
			r3 = fma(r4, 1.6666666045784937, 0.80000001192092896)
			r2 = fma(K[13], 0.10000000149011612, r12)
			r12 = fma(r4, 1.6666666045784937, 0.80000001192092896)
			r15 = fma(r4, 1.6666666045784937, 0.80000001192092896)
			r4 = fma(r3, r13, r14)
			r14 = fma(r2, r2, r9)
			r9 = fma(r12, r13, r6)
			r12 = sqrt(r14)
			r14 = fma(r15, r13, r8)
			r13 = fma(r5, 1, r4)
			r4 = fma(r5, 1, r9)
			r9 = fma(r5, 1, r14)
			r5 = (r10 * r13)
			r13 = (r4 * r1)
			r4 = (r7 * r12)
			r7 = (r9 * r11)
			r9 = (r5 * D[3][2])
			r5 = (r13 * D[3][3])
			r13 = (r7 * D[3][4])
			K[6] = (r9 * r4)
			K[7] = (r5 * r4)
			K[8] = (r13 * r4)
			K[18] = (0.0 - W[19][3])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[4] then
			r1 = i2f(K[21])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[6] * r8)
			r8 = (K[7] * r5)
			r5 = (K[8] * r7)
			r7 = (r6 * K[19])
			r9 = (r6 * K[15])
			r10 = (r6 * K[24])
			r6 = fma(r8, K[16], r7)
			r7 = fma(r8, K[11], r9)
			r9 = fma(r8, K[25], r10)
			r8 = fma(r5, K[14], r6)
			r6 = fma(r5, K[10], r7)
			r7 = fma(r5, K[17], r9)
			r5 = (K[12] + r8)
			r8 = (K[9] + r6)
			r6 = (K[22] + r7)
			r7 = fma(K[23], 0.10000000149011612, r5)
			r5 = fma(K[20], 0.10000000149011612, r8)
			r8 = fma(K[13], 0.10000000149011612, r6)
			r6 = (r7 * W[10][1])
			r9 = (r7 * W[11][1])
			r10 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r11)
			r11 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[9][3], r9)
			r9 = fma(r8, W[8][3], r10)
			r10 = (r11 + W[10][4])
			r11 = (r7 + W[11][4])
			r7 = (r6 + W[9][4])
			r6 = (r9 + W[8][4])
			r9 = (r10 + K[18])
			r2 = r6
			r3 = r7
			r1 = r9
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

