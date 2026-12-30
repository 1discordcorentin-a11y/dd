-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_end__takai_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r6 = (D[8][1] * D[8][1])
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = (r1 + D[2][4])
			r1 = fma(D[8][2], D[8][2], r6)
			r6 = (D[9][1] * D[9][1])
			r11 = (D[10][1] * D[10][1])
			r12 = mn(0.0, r2)
			r2 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][3], D[8][3], r1)
			r1 = A.ScaleAttr[4]
			r13 = fma(D[10][2], D[10][2], r11)
			r11 = sqrt(r6)
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = (r4 * 1)
			r4 = fma(D[9][3], D[9][3], r2)
			r2 = fma(D[10][3], D[10][3], r13)
			r13 = sqrt(r4)
			r15 = (r12 + r3)
			r3 = sqrt(r2)
			r12 = (r5 * 1)
			K[8] = (r11 > 0.0)
			r11 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = r6
			r18 = r7
			r19 = r12
			r20 = r4
			r21 = r8
			r22 = r2
			r23 = r1
			r24 = (r10 * r10)
			if K[8] then
				r25 = rsq(r6)
				r17 = r25
			end
			r25 = r17
			r6 = (r24 * 0)
			r24 = (r13 > 0.0)
			r13 = (r15 * 1)
			r15 = (r3 > 0.0)
			r3 = (r6 * 0.5)
			r26 = (r3 * (-1))
			r3 = (r6 * 0.5)
			r27 = (r3 * 0)
			r3 = (r6 * 0.5)
			r6 = (r3 * 0)
			K[9] = (r13 * D[3][2])
			r13 = r10
			if r24 then
				r3 = rsq(r4)
				r13 = r3
			end
			r3 = fma(r10, r7, r6)
			if K[8] then
				K[21] = (r17 * D[10][1])
			end
			if K[8] then
				r6 = (r17 * D[8][1])
				r18 = r6
			end
			r6 = fma(r10, r9, r27)
			K[19] = r18
			if K[8] then
				r18 = (r17 * D[9][1])
				r25 = r18
			end
			K[18] = r25
			if (not K[8]) then
				K[19] = 0
			end
			if (not K[8]) then
				K[18] = 0
			end
			K[12] = (r14 * D[3][3])
			r14 = fma(r10, r8, r26)
			r8 = fma(r3, r1, r11)
			K[22] = (r12 * D[3][4])
			if r15 then
				r12 = rsq(r2)
				r19 = r12
			end
			if r24 then
				r12 = (r13 * D[8][2])
				r20 = r12
			end
			K[20] = r20
			if r24 then
				r20 = (r13 * D[9][2])
				r21 = r20
			end
			K[17] = r21
			if (not r24) then
				K[20] = 0
			end
			if (not r24) then
				K[17] = 0
			end
			r21 = fma(r14, r1, r5)
			r5 = (r8 * D[4][1])
			r14 = fma(r6, r1, r16)
			r1 = (r8 * D[5][1])
			r6 = fma(r21, D[4][2], r5)
			r16 = r5
			if r15 then
				r5 = (r19 * D[8][3])
				r22 = r5
			end
			K[15] = r22
			if (not r15) then
				K[15] = 0
			end
			r22 = (r8 * D[6][1])
			r8 = K[15]
			if r24 then
				r5 = (r13 * D[10][2])
				r16 = r5
			end
			r5 = fma(r21, D[5][2], r1)
			r1 = fma(r14, D[4][3], r6)
			K[16] = r16
			if (not r24) then
				K[16] = 0
			end
			if r15 then
				r24 = (r19 * D[9][3])
				r23 = r24
			end
			K[7] = r23
			if (not r15) then
				K[7] = 0
			end
			r23 = fma(r21, D[6][2], r22)
			r21 = fma(r14, D[5][3], r5)
			K[14] = (r1 + D[4][4])
			if r15 then
				r1 = (r19 * D[10][3])
				r8 = r1
			end
			K[13] = r8
			if (not r15) then
				K[13] = 0
			end
			r15 = fma(r14, D[6][3], r23)
			K[11] = (r21 + D[5][4])
			K[10] = (r15 + D[6][4])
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
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r9 = r5
			if K[8] then
				r9 = K[21]
			end
			r5 = r9
			r9 = (K[9] * r6)
			if (not K[8]) then
				r5 = 0
			end
			r6 = (r9 * r5)
			r5 = (r9 * K[19])
			r10 = (r9 * K[18])
			r9 = (K[12] * r8)
			r8 = (K[22] * r7)
			r7 = fma(r9, K[20], r5)
			r5 = fma(r9, K[17], r10)
			r10 = fma(r8, K[15], r7)
			r7 = fma(r9, K[16], r6)
			r9 = fma(r8, K[7], r5)
			r5 = (K[14] + r10)
			r10 = fma(r8, K[13], r7)
			r7 = (K[11] + r9)
			r9 = (r5 * W[9][1])
			r8 = (r5 * W[10][1])
			r6 = (r5 * W[8][1])
			r11 = (r5 * W[11][1])
			r5 = (K[10] + r10)
			r10 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[8][2], r6)
			r6 = fma(r7, W[11][2], r11)
			r7 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[10][3], r9)
			r9 = fma(r5, W[8][3], r8)
			r8 = fma(r5, W[11][3], r6)
			r5 = (r7 + W[9][4])
			r7 = (r10 + W[10][4])
			r10 = (r9 + W[8][4])
			r9 = (r8 + W[11][4])
			r2 = r10
			r3 = r5
			r1 = r7
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

