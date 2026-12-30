-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__swirl.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = (D[9][1] * D[9][1])
			r7 = (D[8][1] * D[8][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][2], D[8][2], r7)
			r7 = (D[10][1] * D[10][1])
			r9 = (r1 + D[2][4])
			r1 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r1)
			r10 = mn(0.0, r2)
			r2 = sqrt(r8)
			r11 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[4]
			r12 = (r5 * 1)
			r5 = (r10 + (-0.0))
			r10 = clamp(r5, 0.0, 1.0)
			r5 = fma(D[10][3], D[10][3], r11)
			K[22] = (r12 * D[3][4])
			r12 = sqrt(r5)
			K[19] = (r6 > 0.0)
			r6 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r14 = (r10 + r3)
			r3 = (r2 > 0.0)
			r2 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = (r4 * 1)
			r4 = r1
			r17 = r11
			r18 = r5
			r19 = r13
			if K[19] then
				r20 = rsq(r1)
				r4 = r20
			end
			r20 = (r14 * 1)
			r14 = r20
			r1 = (r9 * r9)
			r21 = (r12 > 0.0)
			K[14] = (r20 * D[3][2])
			if r3 then
				r20 = rsq(r8)
				r14 = r20
			end
			r20 = r14
			r12 = (r1 * 0)
			r1 = (r12 * 0.5)
			r22 = (r1 * 0)
			r1 = (r12 * 0.5)
			r23 = (r1 * (-1))
			r1 = (r12 * 0.5)
			r12 = (r1 * 0)
			r1 = fma(r9, r6, r22)
			r6 = r8
			if r21 then
				r8 = rsq(r5)
				r6 = r8
			end
			r8 = r6
			if r3 then
				r5 = (r14 * D[8][1])
				r22 = r5
			else
				r22 = 1
			end
			K[11] = (r16 * D[3][3])
			K[13] = r22
			if (not r3) then
				K[13] = 0
			end
			r22 = fma(r9, r11, r23)
			r11 = fma(r9, r13, r12)
			r12 = K[13]
			if K[19] then
				r9 = (r4 * D[8][2])
				r17 = r9
			end
			K[18] = r17
			if (not K[19]) then
				K[18] = 0
			end
			r17 = fma(r1, r7, r2)
			if (not r21) then
				r18 = 0
			end
			r2 = fma(r22, r7, r10)
			K[7] = r18
			if r21 then
				r18 = (r6 * D[8][3])
				K[7] = r18
			end
			if r3 then
				r18 = (r14 * D[9][1])
				r19 = r18
			end
			r18 = (r17 * D[4][1])
			K[20] = r19
			r19 = r18
			if (not r3) then
				K[20] = 0
			end
			r22 = fma(r11, r7, r15)
			if K[19] then
				r7 = (r4 * D[9][2])
				r12 = r7
			end
			K[8] = r12
			if (not K[19]) then
				K[8] = 0
			end
			r12 = (r17 * D[5][1])
			r7 = fma(r2, D[4][2], r18)
			if r3 then
				r18 = (r14 * D[10][1])
				r20 = r18
			end
			K[9] = r20
			if (not r3) then
				K[9] = 0
			end
			r3 = (r17 * D[6][1])
			r17 = fma(r2, D[5][2], r12)
			r12 = fma(r22, D[4][3], r7)
			if r21 then
				r7 = (r6 * D[9][3])
				r19 = r7
			end
			K[16] = r19
			if (not r21) then
				K[16] = 0
			end
			r19 = fma(r22, D[5][3], r17)
			if K[19] then
				K[17] = (r4 * D[10][2])
			end
			r4 = fma(r2, D[6][2], r3)
			K[15] = (r12 + D[4][4])
			K[12] = (r19 + D[5][4])
			if r21 then
				r19 = (r6 * D[10][3])
				r8 = r19
			end
			K[21] = r8
			if (not r21) then
				K[21] = 0
			end
			r21 = fma(r22, D[6][3], r4)
			K[10] = (r21 + D[6][4])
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
			r5 = (K[22] * r7)
			r7 = fma(0.5, 0.23000000417232513, r6)
			r6 = (K[14] * r8)
			r8 = (K[11] * r7)
			r7 = (r6 * K[13])
			r9 = fma(r8, K[18], r7)
			r7 = fma(r5, K[7], r9)
			r9 = (r6 * K[20])
			r10 = r9
			r11 = fma(r8, K[8], r9)
			r9 = (r6 * K[9])
			if K[19] then
				r10 = K[17]
			end
			r6 = r10
			if (not K[19]) then
				r6 = 0
			end
			r10 = fma(r5, K[16], r11)
			r11 = fma(r8, r6, r9)
			r6 = (K[15] + r7)
			r7 = (K[12] + r10)
			r10 = fma(r5, K[21], r11)
			r11 = (r6 * W[11][1])
			r5 = (r6 * W[10][1])
			r9 = (r6 * W[9][1])
			r8 = (r6 * W[8][1])
			r6 = (K[10] + r10)
			r10 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[8][2], r8)
			r8 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[10][3], r11)
			r11 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r9)
			r9 = (r8 + W[11][4])
			r8 = (r10 + W[10][4])
			r10 = (r11 + W[9][4])
			r11 = (r5 + W[8][4])
			r3 = r11
			r4 = r10
			r1 = r8
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

