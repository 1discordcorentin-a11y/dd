-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__splash_1_r.lua
local H = ...
local clamp = H.clamp
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.ScaleAttr[1]
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = (r5 * r5)
			r16 = fma(r7, r7, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r9, r9, r13)
			r13 = A.RandomAttr[1]
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r15)
			r18 = sqrt(r16)
			r19 = sqrt(r17)
			r20 = (r14 > 0.0)
			r14 = (r18 > 0.0)
			r21 = (r19 > 0.0)
			r22 = mn(0.0, r13)
			r13 = r16
			r23 = r18
			r18 = r19
			r19 = r12
			if r20 then
				r24 = rsq(r15)
				r15 = r24
			else
				r15 = 0
			end
			r24 = r15
			if r14 then
				r25 = rsq(r16)
				r13 = r25
			end
			if r21 then
				r25 = rsq(r17)
				r17 = r25
			else
				r17 = 0
			end
			if (not r14) then
				r23 = 0
			end
			r25 = (r22 + (-0.0))
			r22 = clamp(r25, 0.0, 1.0)
			r25 = r23
			if (not r14) then
				r18 = 0
			end
			r23 = r18
			r18 = (r22 + r12)
			if r20 then
				r22 = (r15 * r2)
				r12 = r22
			else
				r12 = 0
			end
			if r20 then
				r22 = (r15 * r7)
				r16 = r22
			else
				r16 = 0
			end
			if r20 then
				r22 = (r15 * r10)
				r19 = r22
			end
			r22 = r19
			if r14 then
				r19 = (r13 * r4)
				r23 = r19
			end
			if r14 then
				r19 = (r13 * r6)
				r25 = r19
			end
			if r14 then
				r14 = (r13 * r9)
				r13 = r14
			else
				r13 = 0
			end
			if r21 then
				r14 = (r17 * r5)
				r19 = r14
			else
				r19 = 0
			end
			if r21 then
				r14 = (r17 * r8)
				r15 = r14
			else
				r15 = 0
			end
			if r21 then
				r14 = (r17 * r11)
				r24 = r14
			end
			r14 = r24
			if (not r20) then
				r22 = 0
			end
			if (not r21) then
				r14 = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r17 = (r1 + D[2][4])
			r26 = (r17 * (-0.73696553683865695))
			r27 = exp2(r26)
			r26 = fma((-1.9576153129068878), r27, 1.9576153129068878)
			r27 = (0.0 - r26)
			r26 = (r17 + r27)
			r27 = (r26 * 2.5000001490116208)
			r26 = (r27 * 0)
			r27 = (r26 * 0)
			r28 = (r26 * (-1))
			r29 = (r26 * 0)
			r26 = (r28 * r16)
			r30 = (r28 * r15)
			r31 = (r28 * r25)
			r28 = fma(r27, r12, r26)
			r26 = fma(r27, r19, r30)
			r30 = fma(r27, r23, r31)
			r27 = (r17 * (-0.73696553683865695))
			r17 = exp2(r27)
			r27 = fma(r17, (-2.5000001490116208), 2.5000001490116208)
			r17 = (r1 * (-0.73696553683865695))
			r31 = exp2(r17)
			r17 = fma((-1.9576153129068878), r31, 1.9576153129068878)
			r31 = (0.0 - r17)
			r17 = (r1 + r31)
			r31 = (r17 * 2.5000001490116208)
			r17 = (r31 * 0)
			r31 = (r17 * 0)
			r32 = (r17 * (-1))
			r33 = (r17 * 0)
			r17 = (r32 * r15)
			r15 = (r32 * r16)
			r16 = (r32 * r25)
			r25 = fma(r29, r14, r26)
			r26 = fma(r29, r22, r28)
			r28 = (r1 < 0.0010000000474974513)
			r32 = fma(r31, r19, r17)
			r17 = fma(r29, r13, r30)
			r30 = fma(r31, r12, r15)
			r12 = fma(r31, r23, r16)
			r31 = fma(r27, r24, r25)
			r25 = fma(r27, r20, r26)
			r26 = fma(r33, r14, r32)
			r14 = fma(r27, r21, r17)
			r27 = fma(r33, r22, r30)
			r30 = fma(r33, r13, r12)
			r12 = (r1 * (-0.73696553683865695))
			r1 = exp2(r12)
			r12 = fma(r1, (-2.5000001490116208), 2.5000001490116208)
			r1 = fma(r12, r20, r27)
			r27 = fma(r12, r24, r26)
			r26 = fma(r12, r21, r30)
			r12 = r26
			r26 = r1
			r1 = r27
			if r28 then
				r28 = (r21 * r21)
				r27 = fma(r20, r20, r28)
				r28 = fma(r24, r24, r27)
				r27 = rsq(r28)
				r28 = (r27 * r21)
				r21 = (r27 * r20)
				r20 = (r27 * r24)
				r24 = fma(r28, (-0.0010000000474974513), r14)
				r28 = fma(r21, (-0.0010000000474974513), r25)
				r21 = fma(r20, (-0.0010000000474974513), r31)
				r12 = r24
				r26 = r28
				r1 = r21
			end
			r21 = (0.0 - r12)
			r12 = (r14 + r21)
			r21 = (0.0 - r26)
			r26 = (r25 + r21)
			r21 = (0.0 - r1)
			r1 = (r31 + r21)
			r21 = (r3 >= 0)
			r28 = (r21 and 1.0 or 0.0)
			r21 = (r12 * r4)
			r24 = (r12 * r6)
			r20 = fma(r26, r2, r21)
			r21 = (r12 * r9)
			r12 = fma(r26, r7, r24)
			r24 = (r3 + 0)
			r27 = fma(r1, r5, r20)
			r20 = fma(r26, r10, r21)
			r21 = fma(r1, r8, r12)
			r12 = (0.0 + r27)
			r27 = fma(r1, r11, r20)
			r20 = (0.0 + r21)
			r21 = (r12 * r12)
			r1 = (0.0 + r27)
			r27 = fma(r20, r20, r21)
			r21 = fma(r1, r1, r27)
			r27 = sqrt(r21)
			r21 = (r27 < 0.0010000000474974513)
			r27 = (r3 >= 0.090000003576278687)
			r26 = (r27 and 1.0 or 0.0)
			r27 = (r3 >= 1)
			r30 = (r27 and 1.0 or 0.0)
			r27 = (r3 + (-0.090000003576278687))
			r3 = r12
			r12 = r20
			r20 = r1
			if r21 then
				r21 = (r14 * r9)
				r1 = (r14 * r6)
				r33 = (r14 * r4)
				r13 = fma(r25, r10, r21)
				r21 = fma(r25, r7, r1)
				r1 = fma(r25, r2, r33)
				r33 = fma(r31, r11, r13)
				r13 = fma(r31, r8, r21)
				r21 = fma(r31, r5, r1)
				r1 = (0.0 + r33)
				r33 = (0.0 + r13)
				r13 = (0.0 + r21)
				r3 = r13
				r12 = r33
				r20 = r1
			end
			r1 = (r3 * r3)
			r33 = fma(r28, (-1), 1)
			r13 = fma(r12, r12, r1)
			r1 = fma(r28, (-1), 1)
			r21 = fma(r28, (-1), 1)
			r22 = fma(r20, r20, r13)
			r13 = (0.0 - r26)
			r17 = fma(r28, r13, r28)
			r28 = rsq(r22)
			r22 = fma(r24, 1.777777336261908, 1)
			r13 = A.ScaleAttr[2]
			r32 = A.ScaleAttr[3]
			r23 = fma(r24, 1.777777336261908, 1)
			r16 = fma(r22, r17, r1)
			r1 = fma(r24, 1.777777336261908, 1)
			r24 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			r22 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			K[19] = (r28 * r12)
			K[10] = (r28 * r20)
			r20 = fma(r23, r17, r21)
			r23 = A.ScaleAttr[4]
			r21 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			r27 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r29 = (0.0 - W[16][3])
			r19 = (K[19] * r29)
			K[17] = (r28 * r3)
			r3 = (0.0 - r30)
			r28 = fma(r26, r3, r26)
			r3 = fma(r1, r17, r33)
			r1 = (0.0 - W[16][1])
			r17 = (K[10] * r1)
			r1 = (0.0 - W[16][2])
			r33 = (0.0 - r19)
			r19 = fma(K[10], r1, r33)
			r33 = fma(r24, r28, r16)
			r24 = fma(r22, r28, r20)
			r22 = fma(r21, r28, r3)
			r28 = (0.0 - W[16][3])
			r3 = (0.0 - r17)
			r17 = fma(K[17], r28, r3)
			r3 = (0.0 - W[16][2])
			r28 = (K[17] * r3)
			r3 = (r19 * r19)
			r21 = fma(r30, 1.25, r33)
			r33 = fma(r30, 1.25, r24)
			r24 = fma(r30, 1.25, r22)
			r30 = A.EmtMat0Attr[4]
			r22 = (0.0 - W[16][1])
			r20 = (0.0 - r28)
			r28 = fma(K[19], r22, r20)
			r20 = fma(r17, r17, r3)
			r3 = (r18 * r21)
			r21 = (r33 * r13)
			r13 = (r24 * r32)
			r32 = fma(r14, r23, r27)
			r14 = A.EmtMat1Attr[4]
			r27 = fma(r25, r23, r12)
			r25 = fma(r28, r28, r20)
			r20 = rsq(r25)
			K[15] = (r21 * D[3][3])
			r21 = (r32 * r9)
			K[12] = (r3 * D[3][2])
			r3 = (r32 * r4)
			r4 = (r32 * r6)
			r32 = fma(r31, r23, r15)
			r31 = fma(r27, r10, r21)
			r21 = A.EmtMat2Attr[4]
			r10 = fma(r27, r2, r3)
			r3 = fma(r27, r7, r4)
			K[11] = (r28 * r20)
			K[8] = (r19 * r20)
			K[16] = (r13 * D[3][4])
			K[14] = (r17 * r20)
			r20 = fma(r32, r5, r10)
			r5 = (K[19] * K[11])
			r10 = fma(r32, r8, r3)
			r3 = (K[10] * K[8])
			r8 = (0.0 - r5)
			K[21] = fma(K[10], K[14], r8)
			K[20] = (r20 + r30)
			r30 = (K[17] * K[14])
			r20 = (0.0 - r3)
			K[13] = fma(K[17], K[11], r20)
			r20 = fma(r32, r11, r31)
			r32 = (0.0 - r30)
			K[18] = fma(K[19], K[8], r32)
			K[9] = (r10 + r14)
			K[7] = (r20 + r21)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r8)
			r8 = (K[12] * r6)
			r6 = (K[17] * r5)
			r9 = fma(K[8], r8, r6)
			r6 = (K[16] * r7)
			r7 = (K[19] * r5)
			r10 = (K[10] * r5)
			r5 = fma(K[14], r8, r7)
			r7 = fma(K[21], r6, r9)
			r9 = fma(K[11], r8, r10)
			r10 = fma(K[13], r6, r5)
			r5 = (r7 + K[20])
			r7 = fma(K[18], r6, r9)
			r6 = (r10 + K[9])
			r10 = (0.0 + r5)
			r5 = (r7 + K[7])
			r7 = (0.0 + r6)
			r6 = (r10 * W[0][1])
			r9 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r11 = (0.0 + r5)
			r5 = fma(r7, W[0][2], r6)
			r6 = fma(r7, W[1][2], r9)
			r9 = fma(r7, W[2][2], r8)
			r8 = (r10 * W[3][1])
			r12 = fma(r11, W[0][3], r5)
			r5 = fma(r11, W[1][3], r6)
			r6 = fma(r11, W[2][3], r9)
			r9 = fma(r7, W[3][2], r8)
			r8 = (r12 + W[0][4])
			r12 = (r5 + W[1][4])
			r5 = (r6 + W[2][4])
			r6 = fma(r11, W[3][3], r9)
			r9 = (r8 * W[7][1])
			r13 = (r8 * W[6][1])
			r8 = (r5 + 0.10000000149011612)
			r5 = (r6 + W[3][4])
			r6 = fma(r12, W[7][2], r9)
			r9 = fma(r12, W[6][2], r13)
			r13 = (r10 * W[9][1])
			r12 = fma(r8, W[7][3], r6)
			r6 = (r10 * W[11][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r8, W[6][3], r9)
			r9 = fma(r7, W[9][2], r13)
			r13 = fma(r5, W[7][4], r12)
			r12 = fma(r7, W[11][2], r6)
			r6 = (1.0 / r13)
			r13 = fma(r7, W[8][2], r14)
			r14 = fma(r5, W[6][4], r10)
			r10 = fma(r11, W[9][3], r9)
			r9 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[8][3], r13)
			r11 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r14 * r6)
			r14 = (r12 + W[8][4])
			r12 = (r9 * r10)
			r2 = r14
			r4 = r11
			r1 = r12
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

