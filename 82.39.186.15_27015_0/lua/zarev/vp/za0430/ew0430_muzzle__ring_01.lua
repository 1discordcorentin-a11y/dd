-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_muzzle__ring_01.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[30] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[9] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[19] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[30] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[16] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[28] = r12
			else
				K[28] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[26] = r12
			else
				K[26] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r6 = (r4 * 2.0)
			r12 = A.RandomAttr[2]
			r11 = floor(r6)
			r6 = (r9 * 2.0)
			r2 = floor(r6)
			r6 = (r12 * 2.0)
			r13 = (r11 < 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = floor(r6)
			r6 = (r3 + 0)
			r7 = (r2 < 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r13 < 0.0)
			r14 = (r7 and 1.0 or 0.0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r13 > 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.36000001430511475))
			r15 = (0.0 - r5)
			r5 = (r15 + r11)
			r15 = fma(r6, 6.666666666666667, 1)
			r11 = (r2 > 0.0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = fma(r6, 6.666666666666667, 1)
			r16 = fma(r6, 6.666666666666667, 1)
			r6 = fma(r7, 1.4843747351551371, 3.4000000953674316)
			r17 = (r3 >= 0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r7, 1.4843747351551371, 3.4000000953674316)
			r19 = (0.0 - r8)
			r8 = (r19 + r2)
			r19 = fma(r7, 1.4843747351551371, 3.4000000953674316)
			r7 = (0.0 - r14)
			r14 = (r7 + r13)
			r13 = (r3 >= 0.36000001430511475)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r4 + r12)
			r2 = (r4 + r9)
			r20 = fma(r18, (-1), 1)
			r21 = fma(r18, (-1), 1)
			r22 = fma(r18, (-1), 1)
			r23 = (0.0 - r7)
			r24 = fma(r18, r23, r18)
			r18 = fma(r13, 0.5, (-0.5))
			r13 = fma(r2, 0.5, (-0.5))
			r2 = (r12 + r9)
			r23 = fma(r11, r24, r22)
			r22 = (r18 * 0)
			r18 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r2, 0.5, (-0.5))
			r2 = (r14 * 0)
			r14 = fma(r15, r24, r20)
			r15 = fma(r16, r24, r21)
			r16 = (r26 * 0)
			r26 = (r8 * 0)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = fma(r22, 2.0, 0)
			r22 = fma(r18, 2.0, 0)
			r18 = fma(r16, 2.0, 0)
			r16 = (0.0 - r3)
			r21 = fma(r7, r16, r7)
			r16 = (r5 * 0)
			r5 = (r8 * r2)
			r7 = (r18 * r26)
			r24 = fma(r6, r21, r23)
			r6 = A.ScaleAttr[2]
			r23 = fma(r17, r21, r14)
			r17 = fma(r19, r21, r15)
			r15 = (r2 * r13)
			r2 = (r26 * r11)
			r26 = (r16 * r25)
			r21 = fma(r5, (-2.0), r8)
			r8 = fma(r7, (-2.0), r18)
			r18 = fma(r15, (-2.0), r13)
			r15 = (r4 + (-0.5))
			r4 = fma(r2, (-2.0), r11)
			r2 = fma(r26, (-2.0), r25)
			r25 = (r22 * r16)
			r16 = (r9 + (-0.5))
			r9 = (r12 + (-0.5))
			r12 = fma(r15, 0, r18)
			r15 = fma(r25, (-2.0), r22)
			r25 = A.ScaleAttr[3]
			r22 = fma(r16, 0, r2)
			r16 = A.ScaleAttr[4]
			r2 = fma(r9, 0, r4)
			r4 = fma(r3, 4.3499999046325684, r23)
			r23 = fma(r3, 4.3499999046325684, r24)
			r24 = fma(r3, 4.3499999046325684, r17)
			r17 = fma(r21, r1, r12)
			r21 = fma(r15, r1, r22)
			r22 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r3 = fma(r8, r1, r2)
			r2 = (r4 * r6)
			r4 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = (r1 + D[2][4])
			r1 = (r10 * r23)
			r23 = cos(r3)
			r10 = (r9 * r9)
			r18 = sin(r3)
			r3 = cos(r17)
			K[24] = (r2 * D[3][3])
			r2 = sin(r17)
			r17 = sin(r21)
			r26 = (r24 * r25)
			r24 = (r10 * 0)
			r10 = cos(r21)
			r21 = (r24 * 0.5)
			r25 = (r21 * (-1))
			r21 = (r24 * 0.5)
			r11 = (r21 * 0)
			K[12] = (r1 * D[3][2])
			r1 = (r24 * 0.5)
			r24 = (r1 * 0)
			K[17] = (0.0 - r17)
			K[18] = (r10 * r23)
			K[15] = (r26 * D[3][4])
			K[14] = (r10 * r3)
			r26 = (r3 * r23)
			r1 = (r2 * r18)
			r21 = (r2 * r23)
			r23 = (r3 * r18)
			r3 = fma(r9, r22, r24)
			K[21] = fma(r17, r26, r1)
			K[20] = (r10 * r18)
			K[7] = (r10 * r2)
			r2 = (0.0 - r21)
			K[8] = fma(r17, r23, r2)
			r2 = fma(r9, r15, r25)
			r25 = fma(r3, r16, r4)
			r3 = (0.0 - r23)
			K[29] = fma(r17, r21, r3)
			r3 = fma(r9, r12, r11)
			r12 = fma(r2, r16, r6)
			K[10] = fma(r17, r1, r26)
			r17 = (r25 * D[4][1])
			r26 = (r25 * D[6][1])
			r1 = fma(r3, r16, r8)
			r3 = (r25 * D[5][1])
			r25 = fma(r12, D[4][2], r17)
			r17 = fma(r12, D[6][2], r26)
			r26 = fma(r12, D[5][2], r3)
			r3 = fma(r1, D[4][3], r25)
			r25 = fma(r1, D[5][3], r26)
			K[27] = (r3 + D[4][4])
			r3 = fma(r1, D[6][3], r17)
			K[25] = (r25 + D[5][4])
			K[23] = (r3 + D[6][4])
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
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[24] * r8)
			r8 = (K[12] * r6)
			r6 = (r5 * K[17])
			r9 = fma(r8, K[18], r6)
			r6 = (K[15] * r7)
			r7 = (r5 * K[14])
			r10 = fma(r8, K[21], r7)
			r7 = fma(r6, K[20], r9)
			r9 = (r5 * K[7])
			r11 = (0.0 * r5)
			r5 = fma(K[8], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[29], r9)
			r9 = fma(0.0, r8, r11)
			r11 = (0.0 + r5)
			r5 = (r10 * K[22])
			r8 = fma(K[10], r6, r7)
			r7 = (r10 * K[13])
			r12 = fma(r11, K[9], r5)
			r5 = (0.0 + r8)
			r8 = fma(0.0, r6, r9)
			r6 = (r10 * K[30])
			r10 = fma(r11, K[19], r7)
			r7 = fma(r5, K[28], r12)
			r12 = (r8 + 1.0)
			r8 = fma(r11, K[11], r6)
			r6 = fma(r5, K[26], r10)
			r10 = fma(K[27], r12, r7)
			r7 = fma(r5, K[16], r8)
			r8 = fma(K[25], r12, r6)
			r6 = (r10 * W[0][1])
			r5 = (r10 * W[1][1])
			r11 = fma(K[23], r12, r7)
			r12 = (r10 * W[2][1])
			r7 = (r10 * W[11][1])
			r9 = (r10 * W[9][1])
			r13 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r5)
			r5 = fma(r8, W[2][2], r12)
			r12 = (r10 * W[3][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r11, W[0][3], r13)
			r13 = fma(r11, W[1][3], r6)
			r6 = fma(r8, W[11][2], r7)
			r7 = fma(r11, W[2][3], r5)
			r5 = fma(r8, W[3][2], r12)
			r12 = fma(r8, W[9][2], r9)
			r9 = (r10 + W[0][4])
			r10 = (r13 + W[1][4])
			r13 = fma(r8, W[8][2], r14)
			r8 = (r7 + W[2][4])
			r7 = fma(r11, W[3][3], r5)
			r5 = fma(r11, W[11][3], r6)
			r6 = (r9 * W[7][1])
			r14 = (r9 * W[6][1])
			r9 = fma(r11, W[9][3], r12)
			r12 = (r8 + 0.20000000298023224)
			r8 = (r7 + W[3][4])
			r7 = fma(r11, W[8][3], r13)
			r11 = fma(r10, W[7][2], r6)
			r6 = fma(r10, W[6][2], r14)
			r10 = (r7 + W[8][4])
			r7 = fma(r12, W[7][3], r11)
			r11 = fma(r12, W[6][3], r6)
			r6 = fma(r8, W[7][4], r7)
			r7 = fma(r8, W[6][4], r11)
			r11 = (1.0 / r6)
			r6 = (r5 + W[11][4])
			r5 = (r9 + W[9][4])
			r9 = (r7 * r11)
			r11 = (r9 * r6)
			r3 = r10
			r2 = r5
			r1 = r11
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

