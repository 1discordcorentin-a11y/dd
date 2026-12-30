-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__kiba_shita_rim.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[10][2], D[10][2], r5)
			r5 = sqrt(r6)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = sqrt(r9)
			r10 = mn(0.0, r2)
			r2 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r2)
			r11 = (r10 + (-0.0))
			r10 = clamp(r11, 0.0, 1.0)
			r11 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r12 = (r8 > 0.0)
			r8 = (r7 > 0.0)
			r13 = r5
			r14 = r7
			r7 = D[10][3]
			if r11 then
				r15 = rsq(r6)
				r6 = r15
			else
				r6 = 0
			end
			r15 = r6
			if (not r11) then
				r15 = 0
			end
			K[14] = r15
			if r12 then
				r6 = rsq(r9)
				r9 = r6
			else
				r9 = 0
			end
			r6 = r9
			if r8 then
				r16 = rsq(r2)
				r2 = r16
			else
				r2 = 0
			end
			r16 = (r10 + r5)
			r10 = r2
			if r11 then
				r2 = (r15 * D[8][1])
				r13 = r2
			end
			K[25] = r13
			if r11 then
				r13 = (r15 * D[9][1])
				K[17] = r13
			else
				K[17] = 0
			end
			if r12 then
				r13 = (r9 * D[8][2])
				r2 = r13
			else
				r2 = 0
			end
			K[8] = r2
			if r12 then
				r2 = (r9 * D[9][2])
				r4 = r2
			end
			K[12] = r4
			if r11 then
				r4 = (r15 * D[10][1])
				K[14] = r4
			end
			if r12 then
				r4 = (r9 * D[10][2])
				r6 = r4
			end
			K[7] = r6
			if (not r11) then
				K[25] = 0
			end
			if (not r12) then
				K[7] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r8) then
				r10 = 0
			end
			K[22] = r10
			if r8 then
				r12 = (r10 * D[8][3])
				r14 = r12
			end
			K[23] = r14
			if r8 then
				r14 = (r10 * D[9][3])
				r7 = r14
			end
			K[18] = r7
			if r8 then
				r7 = (r10 * D[10][3])
				K[22] = r7
			end
			if (not r8) then
				K[18] = 0
			end
			if (not r8) then
				K[23] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.ScaleAttr[4]
			r7 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r12 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r4 = (r7 * r7)
			r9 = (r4 * 0)
			r4 = (r9 * 0.5)
			r15 = (r4 * (-1))
			r4 = (r9 * 0.5)
			r2 = (r4 * 0)
			r4 = (r9 * 0.5)
			r9 = (r4 * 0)
			r4 = fma(r7, r1, r9)
			r9 = fma(r7, r10, r15)
			r15 = fma(r7, r14, r2)
			r14 = (r3 >= 0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = fma(r4, r8, r12)
			r4 = fma(r9, r8, r11)
			r11 = fma(r15, r8, r6)
			r6 = (r14 * D[4][1])
			r15 = (r14 * D[5][1])
			r8 = fma(r7, (-0.80000001192092896), 0.80000001192092896)
			r9 = fma(r4, D[4][2], r6)
			r6 = (r14 * D[6][1])
			r14 = fma(r4, D[5][2], r15)
			r15 = fma(r11, D[4][3], r9)
			r9 = fma(r4, D[6][2], r6)
			r6 = fma(r11, D[5][3], r14)
			K[20] = (r15 + D[4][4])
			r15 = fma(r11, D[6][3], r9)
			K[16] = (r6 + D[5][4])
			r6 = (0.0 - W[17][1])
			r9 = (K[20] + r6)
			K[15] = (r15 + D[6][4])
			r15 = (0.0 - W[17][2])
			r6 = (K[16] + r15)
			r15 = (r9 * r9)
			r11 = (0.0 - W[17][3])
			r14 = (K[15] + r11)
			r11 = fma(r6, r6, r15)
			r15 = fma(r14, r14, r11)
			r11 = rsq(r15)
			r15 = (0.0 - r11)
			K[21] = (r9 * r15)
			r15 = (0.0 - r11)
			K[24] = (r6 * r15)
			r15 = fma(K[21], 0.10000000149011612, r9)
			r9 = fma(K[24], 0.10000000149011612, r6)
			r6 = (r3 >= 0.15000000596046448)
			r4 = (r6 and 1.0 or 0.0)
			r6 = (r15 * r15)
			r15 = A.ScaleAttr[2]
			r12 = (r3 + 0)
			r3 = (0.0 - r11)
			K[10] = (r14 * r3)
			r3 = fma(r9, r9, r6)
			r6 = (0.0 - r4)
			r9 = fma(r7, r6, r7)
			r6 = fma(r7, (-0.80000001192092896), 0.80000001192092896)
			r2 = A.ScaleAttr[3]
			r10 = fma(r12, 1.3333332008785725, 0.80000001192092896)
			r1 = fma(K[10], 0.10000000149011612, r14)
			r14 = fma(r12, 1.3333332008785725, 0.80000001192092896)
			r13 = fma(r7, (-0.80000001192092896), 0.80000001192092896)
			r7 = fma(r12, 1.3333332008785725, 0.80000001192092896)
			r12 = fma(r10, r9, r6)
			r6 = fma(r1, r1, r3)
			r3 = sqrt(r6)
			r6 = fma(r14, r9, r8)
			r14 = fma(r7, r9, r13)
			r9 = fma(r4, 1, r12)
			r12 = fma(r4, 1, r6)
			r6 = fma(r4, 1, r14)
			r4 = (r16 * r9)
			r16 = (r12 * r15)
			r15 = (r11 * r3)
			r11 = (r4 * D[3][2])
			r4 = (r6 * r2)
			r6 = (r16 * D[3][3])
			K[9] = (r11 * r15)
			r11 = (r4 * D[3][4])
			K[11] = (r6 * r15)
			K[13] = (r11 * r15)
			K[19] = (0.0 - W[19][3])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[11] * r5)
			r5 = (r6 * K[25])
			r9 = (r6 * K[17])
			r10 = (r6 * K[14])
			r6 = (K[13] * r7)
			r7 = fma(r8, K[8], r5)
			r5 = fma(r8, K[12], r9)
			r9 = fma(r8, K[7], r10)
			r10 = fma(r6, K[23], r7)
			r7 = fma(r6, K[18], r5)
			r5 = fma(r6, K[22], r9)
			r6 = (K[20] + r10)
			r10 = (K[16] + r7)
			r7 = (K[15] + r5)
			r5 = fma(K[21], 0.10000000149011612, r6)
			r6 = fma(K[24], 0.10000000149011612, r10)
			r10 = fma(K[10], 0.10000000149011612, r7)
			r7 = (r5 * W[10][1])
			r9 = (r5 * W[8][1])
			r8 = (r5 * W[11][1])
			r11 = (r5 * W[9][1])
			r5 = fma(r6, W[10][2], r7)
			r7 = fma(r6, W[8][2], r9)
			r9 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[9][2], r11)
			r11 = fma(r10, W[10][3], r5)
			r5 = fma(r10, W[8][3], r7)
			r7 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r8)
			r10 = (r11 + W[10][4])
			r11 = (r5 + W[8][4])
			r5 = (r7 + W[11][4])
			r7 = (r9 + W[9][4])
			r9 = (r10 + K[19])
			r2 = r11
			r4 = r7
			r1 = r9
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

