-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_beam__main_ice.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = A.RandomAttr[4]
			r7 = (D[8][1] * D[8][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r7)
			r7 = (D[10][1] * D[10][1])
			r9 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r9)
			r10 = fma(D[10][2], D[10][2], r7)
			r7 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = A.ScaleAttr[2]
			r12 = A.ScaleAttr[3]
			r13 = (r6 > 0.5)
			r6 = i2f(((r13 and tobit(-1) or 0)))
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r4 + r2)
			r14 = (r2 + r3)
			r15 = (r4 + r3)
			r16 = (r3 * 2.0)
			r17 = floor(r16)
			r16 = (r2 * 2.0)
			r18 = floor(r16)
			r16 = (r11 * 1)
			r11 = mn(0.0, r4)
			r19 = fma(r13, 0.5, (-0.5))
			r13 = fma(r14, 0.5, (-0.5))
			r14 = fma(r15, 0.5, (-0.5))
			r15 = r9
			if r7 then
				r20 = (r9 * D[9][1])
				r6 = r20
			end
			K[26] = r6
			if r7 then
				r6 = (r9 * D[10][1])
				r20 = r6
			else
				r20 = 0
			end
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			r6 = (r12 * 1)
			K[16] = r20
			if r7 then
				r20 = (r9 * D[8][1])
				r15 = r20
			end
			K[27] = r15
			if (not r7) then
				K[16] = 0
			end
			if (not r7) then
				K[26] = 0
			end
			if (not r7) then
				K[27] = 0
			end
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = (r4 * 2.0)
			r15 = (r11 + r5)
			r5 = fma(D[10][3], D[10][3], r10)
			K[10] = (r6 * D[3][4])
			r6 = floor(r8)
			r8 = sqrt(r5)
			r10 = (r18 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			K[23] = (r16 * D[3][3])
			r16 = (r18 > 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r17 < 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r17 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r11)
			r11 = (r16 + r18)
			r16 = (r19 * 0)
			r19 = (0.0 - r10)
			r10 = (r19 + r17)
			r17 = r7
			r19 = r5
			r18 = (r6 < 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = (r6 > 0.0)
			r6 = (r18 and 1.0 or 0.0)
			r18 = (r13 * 0)
			r13 = (r14 * 0)
			r14 = fma(r16, 2.0, 0)
			r16 = (r1 + D[2][4])
			r9 = (0.0 - r20)
			r20 = (r9 + r6)
			r9 = sqrt(r7)
			r6 = fma(r18, 2.0, 0.13962633907794952)
			r18 = fma(r13, 2.0, 0)
			K[25] = (r9 > 0.0)
			r9 = (r16 * r16)
			r13 = (r9 * 0)
			r9 = (r13 * 0.5)
			r12 = (r9 * (-1))
			r9 = (r13 * 0.5)
			r21 = (r9 * 0)
			r9 = (r13 * 0.5)
			r13 = (r9 * 0)
			r9 = (r15 * 1)
			K[31] = (r8 > 0.0)
			r8 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r10 * 0)
			r10 = (r20 * 0)
			r20 = (r2 + (-0.5))
			K[20] = (r9 * D[3][2])
			r9 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r14 * r8)
			r2 = (r6 * r23)
			r24 = (r8 * r11)
			r8 = fma(r3, (-2.0), r14)
			r3 = (r23 * r15)
			r23 = (r18 * r10)
			r14 = fma(r2, (-2.0), r6)
			r2 = fma(r24, (-2.0), r11)
			r11 = (r10 * r22)
			r10 = fma(r3, (-2.0), r15)
			r3 = fma(r23, (-2.0), r18)
			r18 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r24 = fma(r11, (-2.0), r22)
			r22 = A.ScaleAttr[4]
			r11 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = fma(r20, 6.2831854820251465, r10)
			r20 = fma(r9, 0, r2)
			r9 = fma(r4, 0, r24)
			r4 = fma(r16, r18, r13)
			r18 = fma(r16, r23, r12)
			r23 = fma(r16, r15, r21)
			r21 = fma(r14, r1, r26)
			r26 = fma(r8, r1, r20)
			r8 = fma(r3, r1, r9)
			r1 = fma(r23, r22, r25)
			r23 = fma(r4, r22, r11)
			r11 = fma(r18, r22, r6)
			r22 = (r23 * D[6][1])
			r18 = (r23 * D[4][1])
			r6 = cos(r8)
			r4 = (r23 * D[5][1])
			r23 = sin(r26)
			r25 = cos(r21)
			r3 = sin(r21)
			r21 = fma(r11, D[6][2], r22)
			r22 = cos(r26)
			r26 = fma(r11, D[4][2], r18)
			r18 = sin(r8)
			if K[25] then
				r8 = rsq(r7)
				r17 = r8
			end
			r8 = fma(r11, D[5][2], r4)
			r4 = fma(r1, D[6][3], r21)
			r21 = fma(r1, D[4][3], r26)
			K[7] = (r6 * r23)
			r26 = (r23 * r25)
			r11 = (r23 * r3)
			r23 = (r22 * r25)
			r7 = (r22 * r3)
			K[8] = (r6 * r25)
			K[22] = (r6 * r22)
			K[9] = (r6 * r3)
			K[11] = fma(r18, r23, r11)
			r3 = (0.0 - r7)
			K[12] = fma(r18, r26, r3)
			r3 = (0.0 - r26)
			K[13] = fma(r18, r7, r3)
			K[32] = fma(r18, r11, r23)
			K[15] = (0.0 - r18)
			r18 = fma(r1, D[5][3], r8)
			if K[25] then
				K[30] = (r17 * D[8][2])
			end
			if K[25] then
				K[29] = (r17 * D[9][2])
			end
			if K[25] then
				r1 = (r17 * D[10][2])
				r17 = r1
			else
				r17 = 0
			end
			K[18] = r17
			if (not K[25]) then
				K[18] = 0
			end
			if K[31] then
				r17 = rsq(r5)
				r5 = r17
			else
				r5 = 0
			end
			if K[31] then
				K[28] = (r5 * D[8][3])
			end
			if K[31] then
				r17 = (r5 * D[10][3])
				r19 = r17
			end
			K[21] = r19
			if K[31] then
				K[24] = (r5 * D[9][3])
			end
			if (not K[31]) then
				K[21] = 0
			end
			K[19] = (r21 + D[4][4])
			K[17] = (r18 + D[5][4])
			K[14] = (r4 + D[6][4])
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r7)
			r7 = (K[23] * r5)
			r5 = (K[20] * r8)
			r8 = nx
			r9 = ny
			r10 = (r7 * K[15])
			r11 = fma(r5, K[8], r10)
			r10 = (K[22] * r9)
			r9 = (r7 * K[7])
			r12 = (r7 * K[22])
			r13 = (0.0 * r7)
			r7 = fma(r5, K[11], r12)
			r12 = fma(r5, K[12], r9)
			r9 = fma(0.0, r5, r13)
			r5 = fma(K[11], r8, r10)
			r10 = fma(K[9], r6, r11)
			r11 = fma(0.0, r6, r9)
			r9 = fma(K[13], r6, r7)
			r8 = fma(K[32], r6, r12)
			r6 = (0.0 + r10)
			r10 = r7
			r7 = r5
			if K[25] then
				r10 = K[30]
			end
			r5 = r10
			if K[25] then
				r7 = K[29]
			end
			r10 = r7
			if (not K[25]) then
				r5 = 0
			end
			r7 = (0.0 + r9)
			r9 = (r6 * K[16])
			r12 = (r6 * K[26])
			r13 = fma(r7, K[18], r9)
			r9 = r12
			if (not K[25]) then
				r10 = 0
			end
			r14 = (r6 * K[27])
			r6 = (0.0 + r8)
			r8 = fma(r7, r5, r14)
			r5 = fma(r7, r10, r12)
			r12 = r14
			if (not K[31]) then
				r9 = 0
			end
			r14 = r9
			if K[31] then
				r14 = K[28]
			end
			if K[31] then
				r12 = K[24]
			end
			r9 = r12
			if (not K[31]) then
				r9 = 0
			end
			r12 = fma(r6, r14, r8)
			r14 = (r11 + 1.0)
			r11 = fma(r6, r9, r5)
			r9 = fma(r6, K[21], r13)
			r13 = fma(K[19], r14, r12)
			r12 = fma(K[17], r14, r11)
			r11 = fma(K[14], r14, r9)
			r9 = (r13 * W[8][1])
			r14 = (r13 * W[10][1])
			r6 = (r13 * W[9][1])
			r5 = (r13 * W[11][1])
			r13 = fma(r12, W[8][2], r9)
			r9 = fma(r12, W[10][2], r14)
			r14 = fma(r12, W[9][2], r6)
			r6 = fma(r12, W[11][2], r5)
			r5 = fma(r11, W[10][3], r9)
			r9 = fma(r11, W[9][3], r14)
			r14 = fma(r11, W[11][3], r6)
			r6 = fma(r11, W[8][3], r13)
			r11 = (r5 + W[10][4])
			r5 = (r9 + W[9][4])
			r9 = (r14 + W[11][4])
			r14 = (r6 + W[8][4])
			r2 = r14
			r4 = r5
			r1 = r11
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

