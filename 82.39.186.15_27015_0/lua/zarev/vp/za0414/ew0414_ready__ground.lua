-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_ready__ground.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (r1 + D[2][4])
			r6 = mn(0.0, r2)
			r7 = (r2 + r3)
			r8 = (r3 + r4)
			r9 = (r2 + r4)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = A.ScaleAttr[1]
			r11 = A.ScaleAttr[2]
			r12 = A.ScaleAttr[3]
			r13 = (r10 * 0)
			r10 = (r6 + (-0.0))
			r6 = clamp(r10, 0.0, 1.0)
			r10 = (r6 + r9)
			r6 = (r11 * 1)
			r11 = (r12 * 1)
			r12 = (D[9][1] * D[9][1])
			r9 = (D[8][1] * D[8][1])
			r14 = fma(D[9][2], D[9][2], r12)
			r12 = fma(D[8][2], D[8][2], r9)
			r9 = fma(D[9][3], D[9][3], r14)
			r14 = (r4 * 2.0)
			r15 = sqrt(r9)
			r16 = fma(D[8][3], D[8][3], r12)
			r12 = floor(r14)
			r14 = (r2 * 2.0)
			r17 = (D[10][1] * D[10][1])
			r18 = floor(r14)
			r14 = r16
			r19 = r9
			r20 = fma(D[10][2], D[10][2], r17)
			K[11] = (r11 * D[3][4])
			r11 = (r3 * 2.0)
			r17 = (r7 * 0)
			r7 = floor(r11)
			r11 = fma(D[10][3], D[10][3], r20)
			r20 = sqrt(r11)
			r21 = (r1 * (-0.014499555797527194))
			r1 = (r12 < 0.0)
			r22 = (r1 and 1.0 or 0.0)
			r1 = (r8 * 0)
			r8 = (r12 > 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = fma(r13, 2.0, 0)
			r13 = (r18 < 0.0)
			r23 = (r13 and 1.0 or 0.0)
			r13 = fma(r17, 2.0, 0)
			r17 = (r18 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = r11
			r24 = sqrt(r16)
			r25 = fma(r1, 2.0, 0)
			r1 = (r7 < 0.0)
			r26 = (r1 and 1.0 or 0.0)
			r1 = exp2(r21)
			r21 = (0.0 - r22)
			r22 = (r21 + r12)
			r21 = (0.0 - r23)
			r23 = (r21 + r18)
			r21 = (r7 > 0.0)
			r7 = (r21 and 1.0 or 0.0)
			r21 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r27 = (r23 * 0)
			r23 = (r22 * 0)
			r22 = (0.0 - r26)
			r26 = (r22 + r7)
			r22 = (r24 > 0.0)
			r24 = (r26 * 1)
			r26 = (r25 * r27)
			r7 = (r24 * r1)
			K[14] = (r15 > 0.0)
			r15 = (r8 * r24)
			r24 = fma(r26, (-2.0), r25)
			r26 = (r27 * r12)
			r27 = (r13 * r23)
			r25 = (r23 * r18)
			r23 = A.ScaleAttr[4]
			r28 = fma(r7, (-2.0), r1)
			r1 = fma(r15, (-2.0), r8)
			r8 = fma(r25, (-2.0), r18)
			r18 = (r20 > 0.0)
			r20 = fma(r26, (-2.0), r12)
			r12 = (r10 * 1)
			r10 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			K[27] = (r6 * D[3][3])
			K[28] = (r12 * D[3][2])
			r12 = fma(r27, (-2.0), r13)
			r13 = (r5 * (-0.18442457895482067))
			r27 = exp2(r13)
			r13 = fma((-7.8226830077428211), r27, 7.8226830077428211)
			r27 = (0.0 - r13)
			r13 = (r5 + r27)
			r27 = (r13 * 8.3333330021964311)
			r13 = (r27 * 0)
			r27 = (r13 * 0)
			r6 = (r13 * (-1))
			r15 = (r13 * 0)
			r13 = (r5 * (-0.18442457895482067))
			r5 = exp2(r13)
			r13 = fma(r5, (-8.3333330021964311), 8.3333330021964311)
			r5 = (r3 + (-0.5))
			r3 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r5, 6.2831854820251465, r8)
			r5 = fma(r13, r26, r6)
			r26 = fma(r30, 0, r20)
			r30 = fma(r4, 0, r28)
			r28 = fma(r12, r21, r2)
			r12 = fma(r13, r25, r15)
			r15 = fma(r24, r21, r26)
			r24 = fma(r13, r10, r27)
			r27 = fma(r5, r23, r7)
			r5 = fma(r1, r21, r30)
			r21 = fma(r24, r23, r3)
			r3 = fma(r12, r23, r29)
			r23 = cos(r5)
			r12 = cos(r15)
			r29 = sin(r15)
			r15 = cos(r28)
			r24 = sin(r28)
			r28 = (r21 * D[6][1])
			r1 = (r21 * D[4][1])
			r30 = (r21 * D[5][1])
			r21 = fma(r27, D[6][2], r28)
			K[33] = sin(r5)
			r5 = fma(r27, D[4][2], r1)
			r1 = fma(r27, D[5][2], r30)
			r30 = (r15 * r29)
			r27 = (r12 * r15)
			if r22 then
				r28 = rsq(r16)
				r14 = r28
			end
			K[21] = (r23 * r15)
			if K[14] then
				r15 = rsq(r9)
				r19 = r15
			end
			r15 = (r29 * r24)
			r9 = r19
			if r18 then
				r28 = rsq(r11)
				r17 = r28
			end
			r28 = (r12 * r24)
			K[32] = (r23 * r24)
			K[26] = (r23 * r29)
			K[8] = (r23 * r12)
			r23 = fma(r3, D[6][3], r21)
			r21 = fma(r3, D[4][3], r5)
			r5 = fma(r3, D[5][3], r1)
			K[29] = fma(K[33], r27, r15)
			K[31] = fma(K[33], r15, r27)
			r15 = (0.0 - r30)
			K[13] = fma(K[33], r28, r15)
			r15 = (0.0 - r28)
			K[24] = fma(K[33], r30, r15)
			r30 = r21
			r15 = r17
			if r22 then
				r28 = (r14 * D[10][1])
				r27 = r28
			else
				r27 = 0
			end
			K[12] = r27
			if (not r22) then
				K[12] = 0
			end
			if r22 then
				r27 = (r14 * D[9][1])
				r28 = r27
			else
				r28 = 1.4012984643248171e-45
			end
			K[10] = r28
			if (not r22) then
				K[10] = 0
			end
			if r22 then
				r28 = (r14 * D[8][1])
				r14 = r28
			else
				r14 = 1.4012984643248171e-45
			end
			K[9] = r14
			if (not r22) then
				K[9] = 0
			end
			if K[14] then
				K[7] = (r19 * D[10][2])
			end
			if K[14] then
				r22 = (r19 * D[8][2])
				r14 = r22
			else
				r14 = 0
			end
			K[30] = r14
			if K[14] then
				r14 = (r19 * D[9][2])
				r9 = r14
			end
			K[25] = r9
			if (not K[14]) then
				K[25] = 0
			end
			if (not K[14]) then
				K[30] = 0
			end
			K[19] = (r21 + D[4][4])
			K[18] = (r5 + D[5][4])
			r5 = (K[19] * W[10][1])
			r21 = (K[19] * W[11][1])
			K[15] = (r23 + D[6][4])
			r23 = fma(K[18], W[10][2], r5)
			r5 = fma(K[18], W[11][2], r21)
			r21 = fma(K[15], W[10][3], r23)
			r23 = fma(K[15], W[11][3], r5)
			if r18 then
				r5 = (r17 * D[10][3])
				r30 = r5
			end
			K[22] = r30
			if (not r18) then
				K[22] = 0
			end
			r30 = (r21 + W[10][4])
			r21 = (r23 + W[11][4])
			if r18 then
				r23 = (r17 * D[9][3])
				r5 = r23
			else
				r5 = 0
			end
			r23 = fma(0.0, r21, r30)
			r9 = fma(0.0, r30, r21)
			K[23] = r5
			if r18 then
				r5 = (r17 * D[8][3])
				r15 = r5
			end
			K[20] = r15
			if (not r18) then
				K[23] = 0
			end
			if (not r18) then
				K[20] = 0
			end
			r18 = (1.0 / r9)
			r9 = (r23 * 0)
			r15 = (0.0 - r9)
			r9 = fma(r18, r15, 0)
			r15 = (0.0 - r9)
			r9 = (r23 + r15)
			r15 = (r18 * r9)
			r9 = (0.0 - W[18][2])
			r18 = fma(r15, W[18][4], r9)
			r9 = (1.0 / r18)
			r18 = (0.0 - W[18][3])
			r15 = fma(r9, r18, (-0.5))
			r18 = (r15 * 2)
			r15 = clamp(r18, 0.0, 1.0)
			K[17] = (r15 <= 0.0)
			if (not K[17]) then
			else
				K[16] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = fma(0.5, 0.10000000149011612, r6)
			r6 = (K[11] * r7)
			r7 = (K[28] * r8)
			r8 = (K[27] * r5)
			r5 = nz
			r9 = (r8 * K[8])
			r10 = (r8 * K[13])
			r11 = fma(r7, K[26], r9)
			r9 = (r8 * K[29])
			r12 = (0.0 * r8)
			r8 = fma(0.0, r7, r12)
			r12 = fma(r7, K[31], r10)
			r10 = fma(r7, K[24], r9)
			r7 = (0.0 - r6)
			r9 = fma(K[33], r7, r11)
			r7 = fma(0.0, r6, r8)
			r8 = fma(K[32], r6, r12)
			r12 = fma(K[21], r6, r10)
			r10 = r5
			r5 = (0.0 + r8)
			if K[14] then
				r10 = K[7]
			end
			r8 = r10
			if (not K[14]) then
				r8 = 0
			end
			r10 = (r5 * K[10])
			r6 = (r5 * K[12])
			r11 = (r5 * K[9])
			r5 = (0.0 + r9)
			r9 = fma(r5, K[25], r10)
			r10 = fma(r5, r8, r6)
			r8 = fma(r5, K[30], r11)
			r11 = (0.0 + r12)
			r12 = fma(r11, K[23], r9)
			r9 = fma(r11, K[22], r10)
			r10 = fma(r11, K[20], r8)
			r11 = (r7 + 1.0)
			r7 = fma(K[19], r11, r10)
			r10 = fma(K[15], r11, r9)
			r9 = fma(K[18], r11, r12)
			r11 = (r7 * W[0][1])
			r12 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r5 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r12)
			r12 = fma(r9, W[2][2], r8)
			r8 = fma(r10, W[0][3], r5)
			r5 = fma(r10, W[1][3], r11)
			r11 = fma(r10, W[2][3], r12)
			r12 = (r8 + W[0][4])
			r8 = (r7 * W[3][1])
			r6 = (r5 + W[1][4])
			r5 = (r11 + W[2][4])
			r11 = (r12 * W[7][1])
			r13 = fma(r9, W[3][2], r8)
			r8 = (r12 * W[6][1])
			r12 = (r5 + 0)
			r5 = fma(r6, W[7][2], r11)
			r11 = fma(r10, W[3][3], r13)
			r13 = fma(r6, W[6][2], r8)
			r6 = (r7 * W[11][1])
			r8 = fma(r12, W[7][3], r5)
			r5 = (r11 + W[3][4])
			r11 = fma(r12, W[6][3], r13)
			r13 = (r7 * W[9][1])
			r12 = fma(r5, W[7][4], r8)
			r8 = (r7 * W[8][1])
			r7 = (1.0 / r12)
			r12 = fma(r9, W[9][2], r13)
			r13 = fma(r9, W[11][2], r6)
			r6 = fma(r5, W[6][4], r11)
			r11 = fma(r9, W[8][2], r8)
			r9 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r11)
			r10 = (r6 * r7)
			r6 = (r9 + W[11][4])
			r3 = r6
			r9 = (r13 + W[9][4])
			r13 = (r12 + W[8][4])
			r4 = r9
			r2 = r13
			r13 = (r10 * r6)
			r1 = r13
			if (not K[17]) then
			else
				r1 = K[16]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

