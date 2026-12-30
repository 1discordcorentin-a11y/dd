-- oink.industries
-- lua source: lua/zarev/vp/za0247/cmn_impact_tp07_01__sen.lua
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[3]
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r6)
			r6 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = (r3 + r2)
			r11 = (r2 + r5)
			r12 = (r3 + r5)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r3 * 2.0)
			r14 = floor(r12)
			r12 = fma(D[10][3], D[10][3], r4)
			r4 = mn(0.0, r3)
			r15 = (r8 * 1)
			r8 = (r4 + (-0.0))
			r4 = clamp(r8, 0.0, 1.0)
			K[9] = (r15 * D[3][3])
			r15 = fma(D[9][3], D[9][3], r7)
			r7 = r12
			r8 = (r5 * 2.0)
			r16 = (r14 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r8)
			r8 = (r14 > 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r13 * 0)
			r13 = (r2 * 2.0)
			r18 = (r10 * 0)
			r10 = floor(r13)
			r13 = fma(r8, 2.0, 0)
			r8 = fma(r18, 2.0, 0)
			r18 = (r9 * 1)
			r9 = (r11 * 0)
			r11 = (r4 + r6)
			K[15] = (r18 * D[3][4])
			r18 = (r10 < 0.0)
			r4 = (r18 and 1.0 or 0.0)
			r18 = fma(r9, 2.0, 0)
			r9 = (r10 > 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r11 * 1)
			r11 = (r16 < 0.0)
			r6 = (r11 and 1.0 or 0.0)
			r11 = (r16 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r4)
			r4 = (r11 + r10)
			r11 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = (0.0 - r6)
			r6 = (r20 + r16)
			r20 = sqrt(r15)
			r16 = sqrt(r12)
			r21 = (0.0 - r17)
			r17 = (r21 + r14)
			K[21] = (r9 * D[3][2])
			r9 = (r6 * 0)
			r6 = (r17 * 0)
			r17 = (r4 * 0)
			r4 = (r20 > 0.0)
			r20 = (r16 > 0.0)
			r16 = (r8 * r9)
			r14 = (r13 * r17)
			r21 = fma(r16, (-2.0), r8)
			r16 = (r18 * r6)
			r8 = (r17 * r11)
			r17 = A.ScaleAttr[4]
			r22 = fma(r14, (-2.0), r13)
			r13 = (r1 + D[2][4])
			r14 = fma(r16, (-2.0), r18)
			r18 = fma(r8, (-2.0), r11)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r23 = (r9 * r10)
			r9 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = (r6 * r19)
			r6 = fma(r23, (-2.0), r10)
			r23 = fma(r26, (-2.0), r19)
			r19 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r5 + (-0.5))
			r5 = (r13 * (-1/0))
			r26 = exp2(r5)
			r5 = fma((-0), r26, 0)
			r26 = (0.0 - r5)
			r5 = (r13 + r26)
			r26 = (r5 * 1)
			r5 = (r26 * 0)
			r26 = (r5 * 0)
			r10 = (r5 * (-1))
			r27 = (r5 * 0)
			r5 = (r13 * (-1/0))
			r13 = exp2(r5)
			r5 = fma(r13, (-1), 1)
			r13 = fma(r3, 0, r23)
			r23 = fma(r2, 0.17453292012214661, r18)
			r2 = fma(r5, r8, r26)
			r26 = fma(r5, r16, r27)
			r27 = fma(r19, 0, r6)
			r19 = fma(r5, r11, r10)
			r5 = fma(r22, r1, r23)
			r23 = fma(r14, r1, r13)
			r14 = fma(r2, r17, r9)
			r9 = fma(r21, r1, r27)
			r27 = fma(r19, r17, r24)
			r24 = fma(r26, r17, r25)
			r17 = cos(r5)
			r25 = cos(r23)
			r21 = r23
			r13 = sin(r5)
			r5 = cos(r9)
			r22 = sin(r9)
			r9 = (r14 * D[6][1])
			r10 = (r14 * D[5][1])
			r6 = (r14 * D[4][1])
			r14 = (r1 * (-1/0))
			r18 = exp2(r14)
			r14 = fma((-0), r18, 0)
			r18 = (0.0 - r14)
			r14 = (r1 + r18)
			r18 = (r14 * 1)
			r14 = (r18 * 0)
			r18 = (r14 * 0)
			r3 = (r14 * (-1))
			r28 = (r14 * 0)
			r14 = (r1 * (-1/0))
			r29 = exp2(r14)
			r14 = fma(r29, (-1), 1)
			r29 = (r1 < 0.0010000000474974513)
			r1 = fma(r27, D[6][2], r9)
			r9 = fma(r27, D[5][2], r10)
			r10 = fma(r27, D[4][2], r6)
			r6 = (r5 * r17)
			r27 = (r22 * r17)
			r30 = (r17 * r25)
			r17 = (r13 * r5)
			r31 = (r13 * r22)
			r32 = (r13 * r25)
			r13 = (r5 * r25)
			r5 = (r22 * r25)
			r22 = fma(r14, r11, r3)
			r3 = fma(r14, r16, r28)
			r28 = fma(r14, r8, r18)
			r14 = r28
			r28 = r22
			r22 = r3
			if r29 then
				r29 = (r8 * r8)
				r3 = fma(r11, r11, r29)
				r29 = fma(r16, r16, r3)
				r3 = rsq(r29)
				r29 = (r3 * r8)
				r8 = (r3 * r11)
				r11 = (r3 * r16)
				r16 = fma(r29, (-0.0010000000474974513), r2)
				r29 = fma(r8, (-0.0010000000474974513), r19)
				r8 = fma(r11, (-0.0010000000474974513), r26)
				r14 = r16
				r28 = r29
				r22 = r8
			end
			r8 = (0.0 - r14)
			r14 = (r2 + r8)
			r8 = (0.0 - r28)
			r28 = (r19 + r8)
			r8 = (0.0 - r22)
			r22 = (r26 + r8)
			r8 = (r14 * D[4][1])
			r29 = (r14 * D[5][1])
			r16 = fma(r28, D[4][2], r8)
			r8 = (r14 * D[6][1])
			r14 = fma(r28, D[5][2], r29)
			r29 = fma(r22, D[4][3], r16)
			r16 = fma(r28, D[6][2], r8)
			r28 = fma(r22, D[5][3], r14)
			r14 = (0.0 + r29)
			r29 = fma(r22, D[6][3], r16)
			r16 = (0.0 + r28)
			r28 = (r14 * r14)
			r22 = fma(r24, D[6][3], r1)
			r1 = sin(r23)
			r23 = r14
			r14 = r16
			if r4 then
				r8 = rsq(r15)
				r21 = r8
			end
			r8 = (0.0 + r29)
			r29 = fma(r16, r16, r28)
			r16 = fma(r24, D[5][3], r9)
			r9 = fma(r24, D[4][3], r10)
			r10 = fma(r8, r8, r29)
			r29 = sqrt(r10)
			r10 = fma(r1, r6, r31)
			r24 = fma(r1, r31, r6)
			r6 = (r29 < 0.0010000000474974513)
			r29 = (0.0 - r27)
			r31 = fma(r1, r17, r29)
			r29 = r8
			if r4 then
				r8 = (r21 * D[9][2])
				r28 = r8
			else
				r28 = 0
			end
			r8 = r28
			if r4 then
				r28 = (r21 * D[10][2])
				r15 = r28
			else
				r15 = 0
			end
			r28 = (0.0 - r17)
			r17 = fma(r1, r27, r28)
			r28 = r15
			if (not r4) then
				r28 = 0
			end
			r15 = r28
			if (not r4) then
				r8 = 0
			end
			r27 = r8
			if r6 then
				r6 = (r2 * D[6][1])
				r11 = (r2 * D[5][1])
				r3 = (r2 * D[4][1])
				r2 = fma(r19, D[6][2], r6)
				r6 = fma(r19, D[5][2], r11)
				r11 = fma(r19, D[4][2], r3)
				r3 = fma(r26, D[6][3], r2)
				r2 = fma(r26, D[5][3], r6)
				r6 = fma(r26, D[4][3], r11)
				r11 = (0.0 + r3)
				r3 = (0.0 + r2)
				r2 = (0.0 + r6)
				r23 = r2
				r14 = r3
				r29 = r11
			end
			if r20 then
				r11 = rsq(r12)
				r12 = r11
			else
				r12 = 0
			end
			r11 = (r23 * r23)
			r3 = r11
			if r4 then
				r2 = (r21 * D[8][2])
				r7 = r2
			end
			r2 = (r14 * r28)
			r21 = (r29 * r8)
			r6 = fma(r14, r14, r11)
			r11 = (r21 == r2)
			r2 = fma(r29, r29, r6)
			r21 = rsq(r2)
			r2 = r7
			r7 = r6
			if r20 then
				r6 = (r12 * D[8][3])
				r3 = r6
			end
			r6 = r3
			if r20 then
				r3 = (r12 * D[9][3])
				r26 = r3
			else
				r26 = 0.69999998807907104
			end
			r3 = r26
			if (not r4) then
				r2 = 0
			end
			r4 = r2
			if r20 then
				r26 = (r12 * D[10][3])
				r7 = r26
			end
			r26 = r7
			if (not r20) then
				r3 = 0
			end
			if (not r20) then
				r6 = 0
			end
			if (not r20) then
				r26 = 0
			end
			r20 = (r21 * r14)
			if r11 then
				r14 = fma(r6, 0.0010000000474974513, r2)
				r4 = r14
			end
			if r11 then
				r14 = fma(r26, 0.0010000000474974513, r28)
				r15 = r14
			end
			if r11 then
				r11 = fma(r3, 0.0010000000474974513, r8)
				r27 = r11
			end
			r11 = (r21 * r29)
			r29 = (r21 * r23)
			r23 = (0.0 - r15)
			r21 = (r20 * r23)
			r23 = (0.0 - r4)
			r8 = (r11 * r23)
			r23 = (0.0 - r27)
			r3 = (0.0 - r21)
			r21 = fma(r11, r23, r3)
			r3 = (0.0 - r15)
			r15 = (0.0 - r8)
			r8 = fma(r29, r3, r15)
			r3 = (0.0 - r27)
			r27 = (r29 * r3)
			r3 = (r21 * r21)
			r15 = (0.0 - r4)
			r4 = (0.0 - r27)
			r27 = fma(r20, r15, r4)
			r4 = fma(r8, r8, r3)
			r3 = fma(r27, r27, r4)
			r4 = rsq(r3)
			r3 = (r30 * r20)
			r15 = (r10 * r11)
			r23 = (r21 * r4)
			r21 = (r8 * r4)
			r8 = (r27 * r4)
			r4 = (r10 * r29)
			r27 = (r10 * r20)
			r10 = (r30 * r29)
			r14 = (r30 * r11)
			r30 = (r29 * r21)
			r28 = (r11 * r23)
			r26 = fma(r13, r23, r4)
			r4 = fma(r13, r21, r27)
			r27 = (0.0 - r23)
			r2 = fma(r1, r27, r10)
			r10 = fma(r13, r8, r15)
			r13 = (r20 * r8)
			r15 = (0.0 - r8)
			r27 = fma(r1, r15, r14)
			r14 = (0.0 - r30)
			r30 = fma(r20, r23, r14)
			r14 = (r17 * r29)
			r15 = (0.0 - r21)
			r6 = fma(r1, r15, r3)
			r1 = (r17 * r20)
			r20 = (0.0 - r28)
			r28 = fma(r29, r8, r20)
			r29 = (0.0 - r13)
			r13 = fma(r11, r21, r29)
			r29 = (r17 * r11)
			r11 = fma(r5, r23, r14)
			K[18] = fma(r32, r30, r27)
			r27 = fma(r5, r21, r1)
			K[19] = fma(r32, r28, r6)
			K[12] = fma(r32, r13, r2)
			r32 = fma(r5, r8, r29)
			K[20] = fma(r24, r13, r11)
			K[13] = fma(r31, r28, r4)
			K[14] = fma(r31, r13, r26)
			K[17] = fma(r31, r30, r10)
			K[16] = fma(r24, r30, r32)
			K[11] = fma(r24, r28, r27)
			K[7] = (r9 + D[4][4])
			K[10] = (r16 + D[5][4])
			K[8] = (r22 + D[6][4])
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.40000000596046448), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r8)
			r8 = (K[15] * r7)
			r7 = (K[21] * r6)
			r6 = (r5 * K[19])
			r9 = (r5 * K[12])
			r10 = fma(r7, K[13], r6)
			r6 = fma(r7, K[14], r9)
			r9 = (r5 * K[18])
			r5 = fma(r8, K[20], r6)
			r6 = fma(r7, K[17], r9)
			r9 = fma(r8, K[11], r10)
			r10 = (K[7] + r5)
			r5 = fma(r8, K[16], r6)
			r8 = (K[10] + r9)
			r9 = (0.0 + r10)
			r10 = (0.0 + r8)
			r8 = (K[8] + r5)
			r5 = (r9 * W[9][1])
			r6 = (r9 * W[11][1])
			r7 = (r9 * W[10][1])
			r11 = (r9 * W[8][1])
			r9 = (0.0 + r8)
			r8 = fma(r10, W[9][2], r5)
			r5 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[8][2], r11)
			r11 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r7)
			r7 = (r11 + W[11][4])
			r11 = (r5 + W[10][4])
			r5 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r2 = r6
			r3 = r5
			r1 = r11
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

