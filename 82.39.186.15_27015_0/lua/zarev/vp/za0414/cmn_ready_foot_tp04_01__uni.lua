-- oink.industries
-- lua source: lua/zarev/vp/za0414/cmn_ready_foot_tp04_01__uni.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			K[12] = r5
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
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[25] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[21] = r2
			if (not r12) then
				K[21] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[14] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[24] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[14] = r2
			end
			if (not r9) then
				K[24] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r9 * 2.0)
			r11 = floor(r12)
			r12 = (r3 + (-0.14000000059604645))
			r8 = (r2 * 2.0)
			r5 = floor(r8)
			r8 = (r13 < 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r13 > 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r7 = (r11 < 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r10)
			r10 = (r7 + r13)
			r13 = (r3 + (-0.33000001311302185))
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(r12, 0, 1)
			r15 = (r5 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r8, 2.1428567931360143, 1)
			r17 = (r5 > 0.0)
			r5 = (r17 and 1.0 or 0.0)
			r17 = fma(r8, 0, 1)
			r18 = fma(r8, 2.1428567931360143, 1)
			r8 = fma(0.32835825808357988, r13, 1.4900000095367432)
			r19 = fma(0, r13, 1)
			r20 = fma(0.32835825808357988, r13, 1.4900000095367432)
			r13 = (0.0 - r16)
			r16 = (r13 + r5)
			r13 = fma(r12, 1.000000235281477, 1.2999999523162842)
			r5 = (r4 + r9)
			r21 = (0.0 - r6)
			r6 = (r21 + r11)
			r11 = (r9 + r2)
			r21 = (r4 + r2)
			r22 = fma(r12, 1.000000235281477, 1.2999999523162842)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r3 >= 0)
			r23 = (r5 and 1.0 or 0.0)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r21, 0.5, (-0.5))
			r21 = (r1 * (-0.029146317580716615))
			r24 = (r12 * 0)
			r12 = (r3 >= 0.14000000059604645)
			r25 = (r12 and 1.0 or 0.0)
			r12 = (r5 * 0)
			r5 = (r11 * 0)
			r11 = exp2(r21)
			r21 = fma(r24, 2.0, 0)
			r24 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r23, (-1), 1)
			r29 = fma(r23, (-1), 1)
			r30 = fma(r23, (-1), 1)
			r31 = (0.0 - r25)
			r32 = fma(r23, r31, r23)
			r23 = (r3 >= 0.33000001311302185)
			r31 = (r23 and 1.0 or 0.0)
			r23 = (r6 * 0)
			r6 = fma(r12, 2.0, (-0.0026179938577115536))
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r17, r32, r29)
			r29 = (0.0 - r31)
			r17 = fma(r25, r29, r25)
			r25 = fma(r15, r32, r28)
			r15 = fma(r18, r32, r30)
			r30 = (r16 * 0)
			r16 = (0.0 - r3)
			r32 = fma(r31, r16, r31)
			r31 = A.ScaleAttr[3]
			r16 = (r10 * 0)
			r10 = fma(r7, r17, r12)
			r7 = fma(r13, r17, r25)
			r25 = fma(r22, r17, r15)
			r15 = (r21 * r23)
			r22 = fma(r19, r32, r10)
			r19 = A.ScaleAttr[2]
			r10 = (r6 * r30)
			r17 = (r23 * r24)
			r23 = (r16 * r27)
			r13 = (r30 * r26)
			r30 = fma(r5, 2.0, 0)
			r5 = fma(r15, (-2.0), r21)
			r21 = fma(r20, r32, r25)
			r20 = fma(r10, (-2.0), r6)
			r10 = fma(r17, (-2.0), r24)
			r17 = fma(r23, (-2.0), r27)
			r23 = fma(r13, (-2.0), r26)
			r26 = (r30 * r16)
			r16 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r9 + (-0.5))
			r9 = fma(r11, (-50.000047683761295), 50.000047683761295)
			r11 = fma(r8, r32, r7)
			r8 = fma(r26, (-2.0), r30)
			r26 = fma(r16, 0.17453292012214661, r10)
			r10 = fma(r4, 0.17453292012214661, r17)
			r17 = A.ScaleAttr[4]
			r4 = fma(r2, 6.2831854820251465, r23)
			r23 = fma(r3, 1, r22)
			r22 = (r1 + D[2][4])
			r1 = fma(r3, 1.7100000381469727, r21)
			r21 = fma(r3, 1.7100000381469727, r11)
			r3 = fma(r8, r9, r10)
			r8 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r2 = fma(r5, r9, r26)
			r26 = fma(r20, r9, r4)
			r20 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r5 = (r22 * r22)
			r16 = (r23 * r19)
			r19 = (r14 * r21)
			r14 = (r5 * 0)
			r5 = cos(r2)
			r21 = cos(r26)
			K[17] = (r16 * D[3][3])
			r16 = sin(r2)
			r2 = sin(r26)
			r26 = (r1 * r31)
			r1 = sin(r3)
			K[20] = (r19 * D[3][2])
			r19 = cos(r3)
			r3 = (r14 * 0.5)
			r31 = (r3 * 0)
			r3 = (r14 * 0.5)
			r23 = (r3 * (-1))
			r3 = (r14 * 0.5)
			r14 = (r3 * 0)
			r3 = fma(r22, r8, r14)
			K[10] = (r19 * r5)
			r14 = (r5 * r21)
			r8 = (r16 * r2)
			K[8] = (r26 * D[3][4])
			K[9] = (0.0 - r1)
			K[15] = (r19 * r21)
			r26 = fma(r22, r10, r23)
			r10 = (r5 * r2)
			K[11] = fma(r1, r14, r8)
			r5 = (r16 * r21)
			K[28] = (r19 * r2)
			K[22] = (r19 * r16)
			r19 = fma(r22, r11, r31)
			r31 = (0.0 - r5)
			K[18] = fma(r1, r10, r31)
			r31 = fma(r3, r17, r20)
			r3 = (0.0 - r10)
			K[30] = fma(r1, r5, r3)
			r5 = fma(r26, r17, r9)
			K[26] = fma(r1, r8, r14)
			r1 = (r31 * D[4][1])
			r14 = (r31 * D[6][1])
			r8 = (r31 * D[5][1])
			r31 = fma(r19, r17, r4)
			r4 = fma(r5, D[4][2], r1)
			r1 = fma(r5, D[5][2], r8)
			r8 = fma(r31, D[4][3], r4)
			r4 = fma(r5, D[6][2], r14)
			r14 = fma(r31, D[5][3], r1)
			K[23] = (r8 + D[4][4])
			K[27] = (r14 + D[5][4])
			r14 = fma(r31, D[6][3], r4)
			K[19] = (r14 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[20] * r6)
			r6 = (r5 * K[9])
			r9 = (r5 * K[10])
			r10 = (K[8] * r7)
			r7 = fma(r8, K[15], r6)
			r6 = fma(r8, K[11], r9)
			r9 = fma(K[28], r10, r7)
			r7 = (r5 * K[22])
			r11 = fma(K[18], r10, r6)
			r6 = (0.0 * r5)
			r5 = (0.0 + r9)
			r9 = fma(r8, K[30], r7)
			r7 = fma(0.0, r8, r6)
			r6 = (0.0 + r11)
			r11 = (r5 * K[29])
			r8 = fma(K[26], r10, r9)
			r9 = (r5 * K[16])
			r12 = fma(0.0, r10, r7)
			r10 = fma(r6, K[13], r11)
			r11 = (0.0 + r8)
			r8 = (r5 * K[12])
			r5 = fma(r6, K[25], r9)
			r9 = fma(r11, K[24], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r6, K[21], r8)
			r6 = fma(r11, K[7], r5)
			r5 = fma(K[23], r10, r9)
			r9 = fma(r11, K[14], r12)
			r11 = fma(K[27], r10, r6)
			r6 = (r5 * W[11][1])
			r12 = (r5 * W[10][1])
			r8 = (r5 * W[9][1])
			r7 = (r5 * W[8][1])
			r5 = fma(K[19], r10, r9)
			r10 = fma(r11, W[11][2], r6)
			r6 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[9][2], r8)
			r8 = fma(r11, W[8][2], r7)
			r7 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r8)
			r8 = (r7 + W[11][4])
			r7 = (r10 + W[10][4])
			r10 = (r6 + W[9][4])
			r6 = (r12 + W[8][4])
			r2 = r6
			r4 = r10
			r1 = r7
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

