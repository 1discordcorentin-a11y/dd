-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__swirl.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.ScaleAttr[4]
			r4 = (D[9][1] * D[9][1])
			r5 = (D[8][1] * D[8][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = (r1 + D[2][4])
			r1 = mn(0.0, r2)
			r2 = (r1 + (-0.0))
			r1 = clamp(r2, 0.0, 1.0)
			r2 = fma(D[8][3], D[8][3], r4)
			r4 = fma(D[9][3], D[9][3], r7)
			r7 = (r9 * 1)
			r9 = (r1 + r6)
			r1 = sqrt(r4)
			r6 = sqrt(r2)
			r11 = fma(D[10][3], D[10][3], r5)
			r5 = r11
			r12 = (r8 * 1)
			r8 = (r1 > 0.0)
			r1 = sqrt(r11)
			r13 = (r6 > 0.0)
			K[8] = (r1 > 0.0)
			K[21] = (r7 * D[3][4])
			K[14] = (r12 * D[3][3])
			r12 = (r9 * 1)
			K[22] = (r12 * D[3][2])
			r12 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r1 = r12
			r6 = (r10 * r10)
			if r13 then
				r14 = rsq(r2)
				r2 = r14
			else
				r2 = 1
			end
			r14 = (r6 * 0)
			r6 = (r14 * 0.5)
			r15 = (r6 * (-1))
			r6 = (r14 * 0.5)
			r16 = (r6 * 0)
			r6 = (r14 * 0.5)
			r14 = (r6 * 0)
			r6 = r15
			if r13 then
				r17 = (r2 * D[10][1])
				r18 = r17
			else
				r18 = 0
			end
			r17 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			K[16] = r18
			if (not r13) then
				K[16] = 0
			end
			if r8 then
				r18 = rsq(r4)
				r4 = r18
			else
				r4 = 0
			end
			r18 = fma(r10, r9, r15)
			r9 = fma(r10, r7, r16)
			r7 = r4
			if (not r8) then
				r6 = 0
			end
			r4 = fma(r10, r12, r14)
			K[13] = r6
			if (not r8) then
				r1 = 0
			end
			K[11] = r1
			if (not r8) then
				r7 = 0
			end
			K[9] = r7
			if r8 then
				r1 = (r7 * D[10][2])
				K[13] = r1
			end
			r1 = K[13]
			if r13 then
				r6 = (r2 * D[8][1])
				r14 = r6
			else
				r14 = 0
			end
			K[17] = r14
			if r13 then
				r14 = (r2 * D[9][1])
				r2 = r14
			else
				r2 = 0
			end
			K[15] = r2
			if (not r13) then
				K[17] = 0
			end
			if (not r13) then
				K[15] = 0
			end
			if r8 then
				r13 = (r7 * D[8][2])
				K[11] = r13
			end
			if r8 then
				r8 = (r7 * D[9][2])
				K[9] = r8
			end
			r8 = fma(r18, r3, r19)
			if K[8] then
				r19 = rsq(r11)
				r1 = r19
			end
			r19 = fma(r4, r3, r17)
			r4 = fma(r9, r3, r20)
			if K[8] then
				K[12] = (r1 * D[10][3])
			end
			if K[8] then
				r20 = (r1 * D[8][3])
				r5 = r20
			end
			K[20] = r5
			if (not K[8]) then
				K[20] = 0
			end
			if K[8] then
				K[18] = (r1 * D[9][3])
			end
			r1 = (r19 * D[6][1])
			r5 = (r19 * D[5][1])
			r20 = (r19 * D[4][1])
			r19 = fma(r8, D[6][2], r1)
			r1 = fma(r8, D[4][2], r20)
			r20 = fma(r8, D[5][2], r5)
			r8 = fma(r4, D[6][3], r19)
			r19 = fma(r4, D[5][3], r20)
			r20 = fma(r4, D[4][3], r1)
			K[19] = (r8 + D[6][4])
			K[10] = (r20 + D[4][4])
			K[7] = (r19 + D[5][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.23000000417232513, r6)
			r6 = (K[21] * r7)
			r7 = (K[14] * r5)
			r5 = (K[22] * r8)
			r8 = r7
			r9 = (r5 * K[16])
			r10 = fma(r7, K[13], r9)
			r9 = (r5 * K[17])
			r11 = (r5 * K[15])
			r5 = fma(r7, K[11], r9)
			r9 = fma(r7, K[9], r11)
			r7 = r11
			if K[8] then
				r7 = K[12]
			end
			r11 = r7
			if (not K[8]) then
				r11 = 0
			end
			if K[8] then
				r8 = K[18]
			end
			r7 = r8
			if (not K[8]) then
				r7 = 0
			end
			r8 = fma(r6, r11, r10)
			r10 = fma(r6, K[20], r5)
			r5 = fma(r6, r7, r9)
			r9 = (K[19] + r8)
			r8 = (K[10] + r10)
			r10 = (K[7] + r5)
			r5 = (r8 * W[11][1])
			r6 = (r8 * W[10][1])
			r7 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[8][2], r11)
			r11 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[10][3], r8)
			r8 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[8][3], r5)
			r9 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r8 + W[9][4])
			r8 = (r6 + W[8][4])
			r3 = r8
			r4 = r7
			r1 = r11
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

