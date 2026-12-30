-- oink.industries
-- lua source: lua/zarev/vp/za0084/cmn_muzzle_tp12_00__shock_dennki.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[25] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[21] = r10
			else
				K[21] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[14] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[25] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[23] = r2
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[16] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[24] = r2
			else
				K[24] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[16] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r9 * 2.0)
			r11 = floor(r12)
			r12 = (r3 >= 0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r11 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r2 * 2.0)
			r10 = (r13 < 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = floor(r12)
			r12 = (r4 + r2)
			r6 = fma(r8, (-1), 1)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r16 = (r11 > 0.0)
			r11 = (r16 and 1.0 or 0.0)
			r16 = (r3 + (-0.20000000298023224))
			r17 = (0.0 - r7)
			r7 = (r17 + r13)
			r17 = (r10 < 0.0)
			r13 = (r17 and 1.0 or 0.0)
			r17 = fma(r15, 0, 1)
			r18 = (0.0 - r5)
			r5 = (r18 + r11)
			r18 = fma(r16, 0, 1)
			r11 = (r4 + r9)
			r19 = (r9 + r2)
			r20 = fma(r15, 0.4500001601874804, 1)
			r21 = fma(r15, 0, 1)
			r15 = fma(r16, 0.51249996018595978, 1.0900000333786011)
			r22 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r19, 0.5, (-0.5))
			r19 = fma(r16, 0, 1)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, (-1), 1)
			r23 = (r22 * 0)
			r22 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (0.0 - r13)
			r13 = (r26 + r10)
			r10 = (r3 >= 0.20000000298023224)
			r26 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = (r5 * 0)
			r5 = fma(r22, 2.0, 0)
			r22 = fma(r8, (-1), 1)
			r27 = (0.0 - r26)
			r28 = fma(r8, r27, r8)
			r8 = fma(r12, 2.0, 0)
			r12 = (0.0 - r3)
			r27 = fma(r26, r12, r26)
			r12 = (r13 * 0)
			r13 = (r5 * r10)
			r26 = fma(r17, r28, r6)
			r6 = fma(r20, r28, r16)
			r16 = fma(r21, r28, r22)
			r28 = (r7 * 0)
			r7 = (r8 * r12)
			r22 = fma(r18, r27, r26)
			r26 = fma(r15, r27, r6)
			r6 = A.ScaleAttr[2]
			r15 = (r10 * r11)
			r10 = (r28 * r25)
			r18 = fma(r23, 2.0, 0)
			r23 = (r12 * r24)
			r12 = fma(r19, r27, r16)
			r19 = fma(r13, (-2.0), r5)
			r5 = fma(r7, (-2.0), r8)
			r7 = fma(r15, (-2.0), r11)
			r11 = fma(r10, (-2.0), r25)
			r25 = (r18 * r28)
			r28 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r23, (-2.0), r24)
			r23 = A.ScaleAttr[3]
			r24 = (r9 + (-0.5))
			r9 = fma(r25, (-2.0), r18)
			r18 = A.ScaleAttr[4]
			r25 = fma(r28, 0, r7)
			r28 = fma(r4, 6.2831854820251465, r11)
			r11 = fma(r24, 0, r2)
			r24 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r10 = fma(r3, 1.5, r26)
			r26 = fma(r3, 1, r22)
			r22 = fma(r3, 1, r12)
			r12 = fma(r9, r1, r28)
			r9 = fma(r19, r1, r25)
			r19 = fma(r5, r1, r11)
			r5 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r25 = (r10 * r6)
			r10 = (r14 * r26)
			r14 = sin(r12)
			r26 = cos(r9)
			r6 = sin(r9)
			K[22] = (r25 * D[3][3])
			r25 = cos(r12)
			r12 = (r22 * r23)
			r22 = cos(r19)
			K[8] = (r10 * D[3][2])
			r10 = sin(r19)
			r19 = (r7 * (-0.11247471066569367))
			r23 = exp2(r19)
			r19 = fma((-12.826839130869992), r23, 12.826839130869992)
			r23 = (0.0 - r19)
			r19 = (r7 + r23)
			r23 = (r19 * 13.333335452609928)
			r19 = (r23 * 0)
			r23 = (r19 * 0)
			r9 = (r19 * (-1))
			r28 = (r19 * 0)
			r19 = (r7 * (-0.11247471066569367))
			r7 = exp2(r19)
			r19 = fma(r7, (-13.333335452609928), 13.333335452609928)
			r7 = fma(r19, r24, r23)
			K[18] = (r12 * D[3][4])
			K[19] = (0.0 - r14)
			K[28] = (r25 * r22)
			K[17] = (r25 * r26)
			r12 = (r26 * r22)
			r24 = (r6 * r10)
			r23 = fma(r19, r2, r9)
			r2 = (r26 * r10)
			r26 = (r6 * r22)
			K[20] = fma(r14, r12, r24)
			K[7] = (r25 * r10)
			K[30] = (r25 * r6)
			r25 = fma(r19, r4, r28)
			r4 = (0.0 - r26)
			K[27] = fma(r14, r2, r4)
			r4 = fma(r7, r18, r5)
			r7 = (0.0 - r2)
			K[12] = fma(r14, r26, r7)
			K[13] = fma(r14, r24, r12)
			r24 = fma(r23, r18, r1)
			r23 = (r4 * D[4][1])
			r1 = (r4 * D[6][1])
			r12 = (r4 * D[5][1])
			r4 = fma(r25, r18, r11)
			r18 = fma(r24, D[4][2], r23)
			r23 = fma(r24, D[5][2], r12)
			r12 = fma(r4, D[4][3], r18)
			r18 = fma(r24, D[6][2], r1)
			r1 = fma(r4, D[5][3], r23)
			K[26] = (r12 + D[4][4])
			K[10] = (r1 + D[5][4])
			r1 = fma(r4, D[6][3], r18)
			K[11] = (r1 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[22] * r8)
			r8 = (K[8] * r6)
			r6 = (r5 * K[19])
			r9 = (K[18] * r7)
			r7 = fma(r8, K[28], r6)
			r6 = (r5 * K[17])
			r10 = fma(r8, K[20], r6)
			r6 = fma(K[7], r9, r7)
			r7 = (r5 * K[30])
			r11 = (0.0 * r5)
			r5 = fma(K[27], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[12], r7)
			r7 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r10 * K[29])
			r11 = fma(K[13], r9, r6)
			r6 = (r10 * K[21])
			r12 = fma(0.0, r9, r7)
			r9 = fma(r8, K[15], r5)
			r5 = (0.0 + r11)
			r11 = fma(r8, K[14], r6)
			r6 = (r10 * K[25])
			r10 = fma(r5, K[9], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r5, K[24], r11)
			r11 = fma(r8, K[23], r6)
			r8 = fma(K[26], r9, r10)
			r10 = fma(K[10], r9, r12)
			r12 = fma(r5, K[16], r11)
			r11 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r6 = (r8 * W[8][1])
			r7 = (r8 * W[9][1])
			r8 = fma(K[11], r9, r12)
			r9 = fma(r10, W[11][2], r11)
			r11 = fma(r10, W[10][2], r5)
			r5 = fma(r10, W[8][2], r6)
			r6 = fma(r10, W[9][2], r7)
			r7 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r11)
			r11 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[9][3], r6)
			r6 = (r7 + W[11][4])
			r7 = (r9 + W[10][4])
			r9 = (r11 + W[8][4])
			r11 = (r5 + W[9][4])
			r4 = r9
			r3 = r11
			r1 = r7
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

