-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__hammer_rim.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r3 = (A.ScaleAttr[1] * mn(1.0, (0.5 + (r1 * 0.08))))
			r4 = (A.ScaleAttr[2] * mn(1.0, (0.5 + (r1 * 0.08))))
			r5 = (A.ScaleAttr[3] * mn(1.0, (0.5 + (r1 * 0.08))))
			r6 = A.ScaleAttr[4]
			r7 = (D[9][1] * D[9][1])
			r8 = (D[8][1] * D[8][1])
			r9 = fma(D[9][2], D[9][2], r7)
			r7 = (D[10][1] * D[10][1])
			r10 = fma(D[8][2], D[8][2], r8)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r13 = fma(D[9][3], D[9][3], r9)
			r9 = fma(D[10][2], D[10][2], r7)
			r7 = (r1 + D[2][4])
			r1 = sqrt(r13)
			r14 = fma(D[8][3], D[8][3], r10)
			r10 = mn(0.0, r2)
			r2 = sqrt(r14)
			r15 = fma(D[10][3], D[10][3], r9)
			r9 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = (r4 * 1.2450000047683716)
			r4 = sqrt(r15)
			r19 = (r5 * 1.2450000047683716)
			r5 = (r1 > 0.0)
			r1 = r14
			r20 = r13
			r21 = r15
			r22 = r6
			r23 = (r7 * r7)
			r24 = (r2 > 0.0)
			r2 = (r10 + (-0.0))
			r10 = clamp(r2, 0.0, 1.0)
			r2 = (r23 * 0)
			K[22] = (r4 > 0.0)
			K[7] = (r18 * D[3][3])
			r18 = (r10 + r3)
			r10 = (r2 * 0.5)
			r3 = (r10 * 0)
			r10 = (r2 * 0.5)
			r4 = (r10 * (-1))
			r10 = (r2 * 0.5)
			r2 = (r10 * 0)
			r10 = fma(r7, r8, r3)
			r3 = r10
			if r24 then
				r8 = rsq(r14)
				r1 = r8
			end
			r8 = (r18 * 1.2450000047683716)
			r18 = r1
			r1 = r8
			if r5 then
				r14 = rsq(r13)
				r20 = r14
			end
			K[19] = (r19 * D[3][4])
			if K[22] then
				r19 = rsq(r15)
				r21 = r19
			end
			r19 = fma(r7, r11, r4)
			r4 = fma(r7, r12, r2)
			r2 = fma(r10, r6, r9)
			K[17] = (r8 * D[3][2])
			r8 = K[17]
			r10 = r19
			if (not r5) then
				r3 = 0
			end
			r9 = fma(r19, r6, r16)
			K[11] = r3
			if (not r24) then
				r18 = 0
			end
			r3 = fma(r4, r6, r17)
			r17 = (r2 * D[4][1])
			r4 = (r2 * D[5][1])
			r6 = (r2 * D[6][1])
			r2 = r17
			K[14] = r18
			if r24 then
				r16 = (r18 * D[8][1])
				r8 = r16
			end
			K[12] = r8
			if (not r24) then
				K[12] = 0
			end
			r8 = fma(r9, D[4][2], r17)
			r17 = fma(r9, D[5][2], r4)
			r4 = fma(r9, D[6][2], r6)
			if r24 then
				r6 = (r18 * D[9][1])
				r2 = r6
			end
			K[13] = r2
			if r5 then
				r2 = (r20 * D[8][2])
				K[11] = r2
			end
			if (not r24) then
				K[13] = 0
			end
			if r24 then
				r24 = (r18 * D[10][1])
				K[14] = r24
			end
			if r5 then
				r24 = (r20 * D[9][2])
				r22 = r24
			end
			K[10] = r22
			if r5 then
				r22 = (r20 * D[10][2])
				r10 = r22
			end
			K[20] = r10
			if K[22] then
				K[18] = (r21 * D[8][3])
			end
			if K[22] then
				r10 = (r21 * D[9][3])
				r1 = r10
			end
			K[16] = r1
			if K[22] then
				K[9] = (r21 * D[10][3])
			end
			if (not r5) then
				K[10] = 0
			end
			r21 = fma(r3, D[4][3], r8)
			if (not r5) then
				K[20] = 0
			end
			if (not K[22]) then
				K[16] = 0
			end
			r5 = fma(r3, D[5][3], r17)
			K[15] = (r21 + D[4][4])
			r21 = fma(r3, D[6][3], r4)
			K[21] = (r5 + D[5][4])
			K[8] = (r21 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = r5
			r9 = r8
			r10 = (K[7] * r5)
			r5 = (K[17] * r8)
			r8 = (r5 * K[12])
			if K[22] then
				r6 = K[18]
			end
			r11 = r6
			if K[22] then
				r9 = K[9]
			end
			r6 = (K[19] * r7)
			r7 = r9
			if (not K[22]) then
				r11 = 0
			end
			r9 = (r5 * K[13])
			r12 = fma(r10, K[11], r8)
			r8 = (r5 * K[14])
			r5 = fma(r10, K[10], r9)
			r9 = fma(r6, r11, r12)
			r11 = fma(r10, K[20], r8)
			if (not K[22]) then
				r7 = 0
			end
			r8 = fma(r6, K[16], r5)
			r5 = (K[15] + r9)
			r9 = fma(r6, r7, r11)
			r6 = (K[21] + r8)
			r8 = (r5 * W[0][1])
			r7 = (r5 * W[1][1])
			r11 = (r5 * W[2][1])
			r10 = (K[8] + r9)
			r9 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r7)
			r7 = fma(r6, W[2][2], r11)
			r11 = fma(r10, W[0][3], r9)
			r9 = (r5 * W[3][1])
			r12 = fma(r10, W[1][3], r8)
			r8 = fma(r10, W[2][3], r7)
			r7 = (r11 + W[0][4])
			r11 = fma(r6, W[3][2], r9)
			r9 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = (r7 * W[7][1])
			r13 = fma(r10, W[3][3], r11)
			r11 = (r7 * W[6][1])
			r7 = (r12 + 0.10000000149011612)
			r12 = fma(r9, W[7][2], r8)
			r8 = (r13 + W[3][4])
			r13 = fma(r9, W[6][2], r11)
			r11 = (r5 * W[11][1])
			r9 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r7, W[7][3], r12)
			r12 = fma(r7, W[6][3], r13)
			r13 = fma(r8, W[7][4], r5)
			r5 = fma(r6, W[11][2], r11)
			r11 = (1.0 / r13)
			r13 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[8][2], r14)
			r6 = fma(r8, W[6][4], r12)
			r8 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[9][3], r13)
			r13 = fma(r10, W[8][3], r9)
			r10 = (r6 * r11)
			r11 = (r8 + W[11][4])
			r8 = (r5 + W[9][4])
			r3 = r11
			r5 = (r13 + W[8][4])
			r13 = (r10 * r11)
			r4 = r5
			r2 = r8
			r1 = r13
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

