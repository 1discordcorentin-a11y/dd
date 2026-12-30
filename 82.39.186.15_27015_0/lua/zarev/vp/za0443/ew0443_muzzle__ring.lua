-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_muzzle__ring.lua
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = mn(0.0, r4)
			r10 = sqrt(r9)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r7 = (r8 + r2)
			r8 = (r10 > 0.0)
			r10 = (r6 > 0.0)
			r6 = D[10][3]
			if r12 then
				r2 = rsq(r5)
				r5 = r2
			else
				r5 = 0
			end
			r2 = r5
			if (not r12) then
				r2 = 0
			end
			K[25] = r2
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if r10 then
				r13 = rsq(r11)
				r6 = r13
			end
			r13 = r6
			if r12 then
				r6 = (r2 * D[8][1])
				K[16] = r6
			else
				K[16] = 0
			end
			if r12 then
				r6 = (r2 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r8 then
				r6 = (r9 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[17] = r11
			if r8 then
				r11 = (r9 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[13] = r6
			if r12 then
				r12 = (r2 * D[10][1])
				K[25] = r12
			end
			if r8 then
				r12 = (r9 * D[10][2])
				r5 = r12
			end
			K[22] = r5
			if (not r8) then
				K[22] = 0
			end
			if (not r8) then
				K[13] = 0
			end
			if (not r8) then
				K[17] = 0
			end
			if (not r10) then
				r13 = 0
			end
			K[14] = r13
			if r10 then
				r8 = (r13 * D[8][3])
				K[23] = r8
			else
				K[23] = 0
			end
			if r10 then
				r8 = (r13 * D[9][3])
				K[7] = r8
			else
				K[7] = 0
			end
			if r10 then
				r10 = (r13 * D[10][3])
				K[14] = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r8 = (r4 * 2.0)
			r5 = floor(r8)
			r8 = (r4 + r10)
			r12 = (r10 + r13)
			r9 = (r4 + r13)
			r2 = fma(r8, 0.5, (-0.5))
			r8 = fma(r12, 0.5, (-0.5))
			r12 = fma(r9, 0.5, (-0.5))
			r9 = (r5 < 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r10 * 2.0)
			r11 = floor(r9)
			r9 = (r5 > 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r14 = (0.0 - r6)
			r6 = (r14 + r5)
			r14 = fma(r9, 6.666666666666667, 1)
			r5 = (r3 >= 0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (r13 * 2.0)
			r16 = fma(r9, 6.666666666666667, 1)
			r17 = floor(r5)
			r5 = (r3 >= 0.36000001430511475)
			r18 = (r5 and 1.0 or 0.0)
			r5 = fma(r9, 6.666666666666667, 1)
			r9 = (r3 + (-0.36000001430511475))
			r19 = (r11 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r15, (-1), 1)
			r21 = (r11 > 0.0)
			r11 = (r21 and 1.0 or 0.0)
			r21 = fma(r15, (-1), 1)
			r22 = fma(r15, (-1), 1)
			r23 = (0.0 - r18)
			r24 = fma(r15, r23, r15)
			r15 = fma(r9, 1.4843747351551371, 3.4000000953674316)
			r23 = fma(r9, 1.4843747351551371, 3.4000000953674316)
			r25 = fma(r9, 1.4843747351551371, 3.4000000953674316)
			r9 = (0.0 - r20)
			r20 = (r9 + r11)
			r11 = (r17 < 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = fma(r14, r24, r21)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r17 > 0.0)
			r17 = (r27 and 1.0 or 0.0)
			r27 = fma(r16, r24, r19)
			r19 = (r12 * 0)
			r12 = (r2 * 0)
			r2 = (0.0 - r9)
			r9 = (r2 + r17)
			r2 = fma(r5, r24, r22)
			r24 = (0.0 - r3)
			r22 = fma(r18, r24, r18)
			r24 = fma(r12, 2.0, 0)
			r12 = (r20 * 0)
			r20 = fma(r19, 2.0, 0)
			r19 = (r8 * 0)
			r8 = fma(r15, r22, r11)
			r15 = fma(r23, r22, r27)
			r23 = fma(r25, r22, r2)
			r22 = (r6 * 0)
			r6 = (r9 * 0)
			r9 = (r24 * r12)
			r2 = fma(r3, 4.3499999046325684, r8)
			r8 = A.ScaleAttr[2]
			r25 = (r20 * r22)
			r27 = A.ScaleAttr[3]
			r11 = (r12 * r21)
			r12 = (r22 * r26)
			r22 = fma(r19, 2.0, 0)
			r19 = fma(r3, 4.3499999046325684, r15)
			r15 = fma(r3, 4.3499999046325684, r23)
			r3 = fma(r11, (-2.0), r21)
			r21 = fma(r12, (-2.0), r26)
			r12 = (r6 * r14)
			r26 = fma(r9, (-2.0), r24)
			r9 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r23 = fma(r25, (-2.0), r20)
			r25 = A.ScaleAttr[4]
			r20 = (r1 + D[2][4])
			r18 = (r22 * r6)
			r6 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r16 = (r4 + (-0.5))
			r4 = (r13 + (-0.5))
			r13 = fma(r12, (-2.0), r14)
			r14 = (r10 + (-0.5))
			r10 = (r20 * r20)
			r12 = fma(r18, (-2.0), r22)
			r22 = fma(r16, 0, r3)
			r16 = fma(r4, 0, r21)
			r4 = (r7 * r2)
			r2 = fma(r14, 0, r13)
			r14 = (r10 * 0)
			r10 = (r19 * r8)
			r8 = fma(r26, r1, r22)
			r26 = fma(r23, r1, r16)
			r16 = (r15 * r27)
			r27 = fma(r12, r1, r2)
			r12 = (r14 * 0.5)
			r2 = (r12 * (-1))
			r12 = (r14 * 0.5)
			r1 = (r12 * 0)
			r12 = (r14 * 0.5)
			r14 = (r12 * 0)
			r12 = cos(r8)
			r15 = fma(r20, r9, r14)
			r9 = sin(r8)
			K[12] = (r10 * D[3][3])
			r10 = cos(r26)
			K[9] = (r16 * D[3][4])
			r16 = cos(r27)
			K[10] = (r4 * D[3][2])
			r4 = sin(r27)
			r27 = fma(r20, r24, r2)
			r24 = sin(r26)
			r26 = fma(r20, r11, r1)
			r11 = fma(r15, r25, r6)
			r6 = fma(r27, r25, r5)
			r5 = fma(r26, r25, r17)
			r17 = (r11 * D[4][1])
			r26 = (r11 * D[5][1])
			K[24] = (r10 * r12)
			r25 = (r12 * r16)
			r27 = (r9 * r4)
			K[21] = (r10 * r16)
			K[20] = (0.0 - r24)
			r15 = (r9 * r16)
			r16 = (r12 * r4)
			K[27] = fma(r24, r25, r27)
			K[26] = (r10 * r9)
			K[29] = (r10 * r4)
			r10 = fma(r6, D[4][2], r17)
			r17 = (0.0 - r15)
			K[11] = fma(r24, r16, r17)
			r17 = (0.0 - r16)
			K[28] = fma(r24, r15, r17)
			K[15] = fma(r24, r27, r25)
			r25 = (r11 * D[6][1])
			r11 = fma(r6, D[5][2], r26)
			r26 = fma(r6, D[6][2], r25)
			r6 = fma(r5, D[4][3], r10)
			r10 = fma(r5, D[6][3], r26)
			r26 = fma(r5, D[5][3], r11)
			K[19] = (r6 + D[4][4])
			K[8] = (r26 + D[5][4])
			K[18] = (r10 + D[6][4])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r4 = 1
			r2 = 0
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = (K[9] * r7)
			r7 = (K[10] * r8)
			r8 = (r6 * K[20])
			r9 = (r6 * K[24])
			r10 = fma(r7, K[21], r8)
			r8 = fma(r7, K[27], r9)
			r9 = (r6 * K[26])
			r11 = fma(r5, K[29], r10)
			r10 = (0.0 * r6)
			r6 = fma(K[11], r5, r8)
			r8 = fma(r7, K[28], r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r7, r10)
			r7 = (0.0 + r6)
			r6 = fma(K[15], r5, r8)
			r8 = (r9 * K[16])
			r10 = fma(0.0, r5, r11)
			r5 = (r9 * K[30])
			r11 = (0.0 + r6)
			r6 = fma(r7, K[17], r8)
			r8 = (r9 * K[25])
			r9 = fma(r7, K[13], r5)
			r5 = fma(r11, K[23], r6)
			r6 = (r10 + 1.0)
			r10 = fma(r7, K[22], r8)
			r7 = fma(r11, K[7], r9)
			r9 = fma(K[19], r6, r5)
			r5 = fma(r11, K[14], r10)
			r11 = fma(K[8], r6, r7)
			r7 = (r9 * W[0][1])
			r10 = fma(K[18], r6, r5)
			r5 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r8 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r5)
			r5 = fma(r11, W[2][2], r6)
			r6 = fma(r10, W[0][3], r8)
			r8 = (r9 * W[3][1])
			r12 = fma(r10, W[1][3], r7)
			r7 = fma(r10, W[2][3], r5)
			r5 = (r6 + W[0][4])
			r6 = fma(r11, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r7 + W[2][4])
			r7 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = fma(r10, W[3][3], r6)
			r6 = (r12 + 0.20000000298023224)
			r12 = fma(r8, W[7][2], r7)
			r7 = fma(r8, W[6][2], r13)
			r8 = (r5 + W[3][4])
			r5 = (r9 * W[11][1])
			r13 = fma(r6, W[7][3], r12)
			r12 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r6, W[6][3], r7)
			r7 = fma(r11, W[11][2], r5)
			r5 = fma(r8, W[7][4], r13)
			r13 = fma(r11, W[9][2], r12)
			r12 = (1.0 / r5)
			r5 = fma(r11, W[8][2], r14)
			r11 = fma(r8, W[6][4], r9)
			r8 = fma(r10, W[11][3], r7)
			r7 = fma(r10, W[9][3], r13)
			r13 = fma(r10, W[8][3], r5)
			r10 = (r8 + W[11][4])
			r8 = (r7 + W[9][4])
			r7 = (r11 * r12)
			r12 = (r13 + W[8][4])
			r13 = (r7 * r10)
			r2 = r12
			r3 = r8
			r1 = r13
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

