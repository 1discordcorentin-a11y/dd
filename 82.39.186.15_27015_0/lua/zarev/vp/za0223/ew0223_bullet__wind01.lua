-- oink.industries
-- lua source: lua/zarev/vp/za0223/ew0223_bullet__wind01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r10 = (r6 > 0.0)
			r6 = sqrt(r9)
			r11 = (r7 > 0.0)
			r7 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = (r6 > 0.0)
			r6 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r6 = 0
			end
			K[25] = r6
			r8 = (r7 + (-0.0))
			r7 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[24] = r2
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r6 * D[8][1])
				K[30] = r9
			else
				K[30] = 0
			end
			if r10 then
				r9 = (r6 * D[9][1])
				K[29] = r9
			else
				K[29] = 0
			end
			if r11 then
				r9 = (r2 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[9] = r13
			if r11 then
				r13 = (r2 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r7 + r5)
			K[18] = r9
			if r10 then
				r10 = (r6 * D[10][1])
				K[25] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[24] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[22] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[12] = r11
			else
				K[12] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[21] = r11
			else
				K[21] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[22] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r10 = floor(r11)
			r11 = (r3 + 0)
			r2 = (r4 + r12)
			r6 = (r12 + r8)
			r9 = (r4 + r8)
			r7 = fma(r2, 0.5, (-0.5))
			r2 = fma(r6, 0.5, (-0.5))
			r6 = fma(r9, 0.5, (-0.5))
			r9 = (r2 * 0)
			r2 = (r6 * 0)
			r6 = (r12 * 2.0)
			r5 = (r10 < 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = floor(r6)
			r6 = (r10 > 0.0)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = A.ScaleAttr[3]
			r16 = (r8 * 2.0)
			r17 = (0.0 - r14)
			r14 = (r17 + r10)
			r17 = floor(r16)
			r16 = fma(r11, 0, 1)
			r10 = fma(r11, 0.50999999046325684, 0.49000000953674316)
			r18 = fma(r11, 0, 1)
			r11 = (r5 < 0.0)
			r19 = (r11 and 1.0 or 0.0)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r7 * 0)
			r7 = fma(r15, (-1), 1)
			r20 = fma(r15, (-0.49000000953674316), 0.49000000953674316)
			r21 = fma(r15, (-1), 1)
			r22 = (0.0 - r19)
			r19 = (r22 + r5)
			r22 = (r17 > 0.0)
			r5 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r15)
			r23 = fma(r3, r22, r15)
			r15 = fma(r11, 2.0, 0)
			r11 = (r17 < 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = A.ScaleAttr[2]
			r22 = fma(r9, 2.0, 0)
			r9 = fma(r2, 2.0, 0)
			r2 = (0.0 - r17)
			r17 = (r2 + r5)
			r5 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r16, r23, r7)
			r7 = fma(r10, r23, r20)
			r20 = fma(r18, r23, r21)
			r21 = (r19 * 0)
			r19 = (r17 * 0)
			r17 = fma(r3, 1, r25)
			r25 = fma(r3, 1, r7)
			r7 = A.ScaleAttr[4]
			r23 = fma(r3, 1, r20)
			r20 = (r15 * r21)
			r3 = (r14 * 0)
			r14 = (r13 * r17)
			r17 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r10 = (r25 * r11)
			r25 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r26 = (r1 + D[2][4])
			r27 = fma(r20, (-2.0), r15)
			r20 = (r22 * r19)
			r15 = (r23 * r6)
			r6 = (r9 * r3)
			r23 = (r21 * r5)
			r21 = (r3 * r24)
			r3 = fma(r20, (-2.0), r22)
			r20 = (r19 * r2)
			r19 = fma(r6, (-2.0), r9)
			r6 = fma(r23, (-2.0), r5)
			r5 = fma(r21, (-2.0), r24)
			r24 = (r4 + (-0.5))
			r4 = fma(r20, (-2.0), r2)
			r2 = (r8 + (-0.5))
			r8 = (r12 + (-0.5))
			r12 = ((-1) * r26)
			r20 = exp2(r12)
			r12 = fma((-1.4426950199999999), r20, 1.4426950199999999)
			r20 = (0.0 - r12)
			r12 = (r20 + r26)
			r20 = (r12 * 2)
			r12 = (r20 * 0)
			r20 = (r12 * 0)
			r21 = (r12 * (-1))
			r23 = (r12 * 0)
			r12 = ((-1) * r26)
			r26 = exp2(r12)
			r12 = fma(r26, (-2), 2)
			r26 = fma(r2, 6.2831854820251465, r5)
			r2 = fma(r24, 0, r6)
			r24 = fma(r8, 0, r4)
			r4 = fma(r12, r17, r20)
			K[27] = (r15 * D[3][4])
			r15 = fma(r12, r13, r21)
			r21 = fma(r19, r1, r26)
			r26 = fma(r27, r1, r2)
			r27 = fma(r3, r1, r24)
			r3 = fma(r12, r18, r23)
			r18 = fma(r4, r7, r25)
			K[14] = (r14 * D[3][2])
			r14 = fma(r15, r7, r11)
			r11 = cos(r26)
			r15 = (r18 * D[4][1])
			r4 = sin(r26)
			r26 = cos(r27)
			r25 = (r18 * D[6][1])
			r23 = sin(r27)
			r27 = (r18 * D[5][1])
			r18 = cos(r21)
			r12 = fma(r3, r7, r16)
			K[7] = sin(r21)
			r21 = fma(r14, D[4][2], r15)
			K[26] = (r10 * D[3][3])
			r10 = fma(r14, D[6][2], r25)
			r25 = fma(r14, D[5][2], r27)
			r14 = fma(r12, D[4][3], r21)
			r21 = (r11 * r26)
			r27 = (r4 * r23)
			K[11] = (r18 * r4)
			r15 = (r11 * r23)
			r3 = (r4 * r26)
			K[15] = (r18 * r11)
			K[17] = (r18 * r26)
			K[16] = fma(K[7], r27, r21)
			K[13] = fma(K[7], r21, r27)
			r21 = (0.0 - r15)
			K[23] = fma(K[7], r3, r21)
			r21 = (0.0 - r3)
			r3 = fma(K[7], r15, r21)
			r21 = (r18 * r23)
			K[28] = (0.0 - r21)
			K[10] = (0.0 - r3)
			r3 = fma(r12, D[6][3], r10)
			r10 = fma(r12, D[5][3], r25)
			K[20] = (r14 + D[4][4])
			K[8] = (r10 + D[5][4])
			K[19] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.20000000298023224, r6)
			r6 = (K[27] * r7)
			r7 = (K[14] * r8)
			r8 = (K[26] * r5)
			r5 = (0.0 - r6)
			r9 = (K[7] * r5)
			r5 = (0.0 * r6)
			r10 = (K[11] * r6)
			r11 = (K[15] * r6)
			r6 = fma(r7, K[17], r9)
			r9 = fma(0.0, r7, r5)
			r5 = fma(K[13], r7, r11)
			r11 = fma(r8, K[28], r6)
			r6 = fma(r7, K[23], r10)
			r7 = fma(r8, K[10], r5)
			r5 = (0.0 + r11)
			r11 = (0.0 - r8)
			r10 = fma(K[16], r11, r6)
			r11 = (0.0 + r7)
			r7 = (r5 * K[30])
			r6 = (r5 * K[25])
			r12 = (0.0 - r8)
			r8 = fma(0.0, r12, r9)
			r9 = (r5 * K[29])
			r5 = (0.0 + r10)
			r10 = fma(r11, K[9], r7)
			r7 = fma(r11, K[24], r6)
			r6 = fma(r11, K[18], r9)
			r9 = (r8 + 1.0)
			r8 = fma(r5, K[12], r10)
			r10 = fma(r5, K[22], r7)
			r7 = fma(r5, K[21], r6)
			r5 = fma(K[20], r9, r8)
			r8 = fma(K[19], r9, r10)
			r10 = fma(K[8], r9, r7)
			r7 = (r5 * W[9][1])
			r9 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[11][2], r9)
			r9 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[8][2], r11)
			r11 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[8][3], r6)
			r8 = (r11 + W[9][4])
			r11 = (r5 + W[11][4])
			r5 = (r7 + W[10][4])
			r7 = (r9 + W[8][4])
			r2 = r7
			r3 = r8
			r1 = r5
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

