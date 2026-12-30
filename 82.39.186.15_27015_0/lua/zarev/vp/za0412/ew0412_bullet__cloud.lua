-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__cloud.lua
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
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[9][2], D[9][2], r4)
			r4 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][3], D[9][3], r6)
			r6 = mn(0.0, r2)
			r2 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r2)
			r11 = (r6 + (-0.0))
			r6 = clamp(r11, 0.0, 1.0)
			r11 = (r9 * 1)
			r9 = (r8 * 1)
			r8 = (r6 + r4)
			r4 = sqrt(r10)
			K[7] = (r11 * D[3][4])
			r11 = fma(D[10][3], D[10][3], r5)
			K[9] = (r9 * D[3][3])
			r9 = r2
			r5 = r10
			r6 = r11
			r12 = (r8 * 1)
			r8 = (r4 > 0.0)
			r4 = (r7 > 0.0)
			r7 = sqrt(r11)
			if r4 then
				r13 = rsq(r2)
				r9 = r13
			end
			K[17] = (r12 * D[3][2])
			r12 = (r7 > 0.0)
			r7 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			r14 = (r1 + D[2][4])
			r1 = (r14 * r14)
			r15 = (r1 * 0)
			r1 = (r15 * 0.5)
			r16 = (r1 * 0)
			r1 = (r15 * 0.5)
			r17 = (r1 * (-1))
			r1 = (r15 * 0.5)
			r15 = (r1 * 0)
			r1 = fma(r14, r7, r16)
			r7 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r19 = fma(r14, r13, r17)
			r13 = r14
			r17 = r1
			if r8 then
				r20 = rsq(r10)
				r5 = r20
			end
			if r4 then
				r20 = (r9 * D[10][1])
				r10 = r20
			else
				r10 = 0
			end
			K[14] = r10
			if r4 then
				r10 = (r9 * D[8][1])
				r20 = r10
			else
				r20 = 0
			end
			K[16] = r20
			if r4 then
				r20 = (r9 * D[9][1])
				r9 = r20
			else
				r9 = 0
			end
			K[15] = r9
			if (not r4) then
				K[14] = 0
			end
			r9 = K[14]
			if (not r4) then
				K[16] = 0
			end
			if (not r4) then
				K[15] = 0
			end
			r4 = fma(r14, r2, r15)
			if r8 then
				r14 = (r5 * D[10][2])
				r9 = r14
			end
			K[11] = r9
			if r8 then
				r9 = (r5 * D[8][2])
				r14 = r9
			else
				r14 = 0
			end
			K[8] = r14
			if r8 then
				r14 = (r5 * D[9][2])
				r13 = r14
			end
			r14 = fma(r19, r3, r16)
			K[19] = r13
			r13 = fma(r4, r3, r18)
			if (not r8) then
				K[11] = 0
			end
			if (not r8) then
				K[8] = 0
			end
			if (not r8) then
				K[19] = 0
			end
			r8 = fma(r1, r3, r7)
			if r12 then
				r7 = rsq(r11)
				r17 = r7
			end
			r7 = r17
			if r12 then
				r11 = (r17 * D[8][3])
				r1 = r11
			else
				r1 = 0
			end
			K[10] = r1
			if r12 then
				r1 = (r17 * D[9][3])
				r6 = r1
			end
			K[21] = r6
			if r12 then
				r6 = (r17 * D[10][3])
				r7 = r6
			end
			K[13] = r7
			if (not r12) then
				K[13] = 0
			end
			if (not r12) then
				K[21] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			r12 = (r8 * D[5][1])
			r7 = (r8 * D[6][1])
			r6 = (r8 * D[4][1])
			r8 = fma(r14, D[6][2], r7)
			r7 = fma(r14, D[5][2], r12)
			r12 = fma(r14, D[4][2], r6)
			r14 = fma(r13, D[6][3], r8)
			r8 = fma(r13, D[5][3], r7)
			r7 = fma(r13, D[4][3], r12)
			K[18] = (r14 + D[6][4])
			K[12] = (r7 + D[4][4])
			K[20] = (r8 + D[5][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r5)
			r5 = (K[7] * r7)
			r7 = (K[17] * r8)
			r8 = (r7 * K[14])
			r9 = (r7 * K[16])
			r10 = (r7 * K[15])
			r7 = fma(r6, K[11], r8)
			r8 = fma(r6, K[8], r9)
			r9 = fma(r6, K[19], r10)
			r10 = fma(r5, K[13], r7)
			r7 = fma(r5, K[10], r8)
			r8 = fma(r5, K[21], r9)
			r9 = (K[18] + r10)
			r10 = (K[12] + r7)
			r7 = (K[20] + r8)
			r8 = (r10 * W[10][1])
			r5 = (r10 * W[9][1])
			r6 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[9][2], r5)
			r5 = (r10 * W[8][1])
			r11 = (r10 * W[11][1])
			r10 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[11][2], r11)
			r7 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r10)
			r10 = fma(r9, W[11][3], r5)
			r5 = (r7 + W[10][4])
			r7 = (r8 + W[8][4])
			r8 = (r10 + W[11][4])
			r10 = (r6 + W[9][4])
			r3 = r7
			r4 = r10
			r1 = r5
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

