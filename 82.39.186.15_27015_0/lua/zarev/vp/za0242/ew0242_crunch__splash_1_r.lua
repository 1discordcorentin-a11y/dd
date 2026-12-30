-- oink.industries
-- lua source: lua/zarev/vp/za0242/ew0242_crunch__splash_1_r.lua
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
			r12 = A.RandomAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = sqrt(r17)
			r19 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r20 = (r14 > 0.0)
			r14 = (r18 > 0.0)
			r21 = mn(0.0, r12)
			r12 = r18
			r18 = r13
			if r19 then
				r22 = rsq(r15)
				r15 = r22
			else
				r15 = 0
			end
			r22 = r15
			if (not r19) then
				r22 = 0
			end
			r15 = r22
			if r20 then
				r23 = rsq(r16)
				r16 = r23
			else
				r16 = 0
			end
			r23 = r16
			if (not r19) then
				r12 = 0
			end
			r16 = r12
			if r14 then
				r12 = rsq(r17)
				r17 = r12
			else
				r17 = 0
			end
			r12 = r17
			if (not r20) then
				r23 = 0
			end
			r17 = (r21 + (-0.0))
			r21 = clamp(r17, 0.0, 1.0)
			r17 = r23
			if (not r14) then
				r12 = 0
			end
			r24 = r12
			r25 = (r21 + r13)
			if r19 then
				r21 = (r22 * r4)
				r16 = r21
			end
			if r19 then
				r21 = (r22 * r6)
				r18 = r21
			end
			r21 = r18
			if r20 then
				r18 = (r23 * r2)
				r13 = r18
			else
				r13 = 0
			end
			if r20 then
				r18 = (r23 * r7)
				r26 = r18
			else
				r26 = 0
			end
			if r14 then
				r18 = (r12 * r5)
				r27 = r18
			else
				r27 = 0
			end
			if r14 then
				r18 = (r12 * r8)
				r28 = r18
			else
				r28 = 0
			end
			if r19 then
				r18 = (r22 * r9)
				r15 = r18
			end
			if r20 then
				r20 = (r23 * r10)
				r17 = r20
			end
			if r14 then
				r14 = (r12 * r11)
				r24 = r14
			end
			if (not r19) then
				r21 = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r20 = (r1 + D[2][4])
			r23 = (r20 * (-0.73696553683865695))
			r18 = exp2(r23)
			r23 = fma((-1.9576153129068878), r18, 1.9576153129068878)
			r18 = (0.0 - r23)
			r23 = (r20 + r18)
			r18 = (r23 * 2.5000001490116208)
			r23 = (r18 * 0)
			r18 = (r23 * 0)
			r22 = (r23 * (-1))
			r29 = (r23 * 0)
			r23 = (r22 * r26)
			r30 = (r22 * r28)
			r31 = (r22 * r21)
			r22 = fma(r18, r13, r23)
			r23 = fma(r18, r27, r30)
			r30 = fma(r18, r16, r31)
			r18 = (r20 * (-0.73696553683865695))
			r20 = exp2(r18)
			r18 = fma(r20, (-2.5000001490116208), 2.5000001490116208)
			r20 = (r1 * (-0.73696553683865695))
			r31 = exp2(r20)
			r20 = fma((-1.9576153129068878), r31, 1.9576153129068878)
			r31 = (0.0 - r20)
			r20 = (r1 + r31)
			r31 = (r20 * 2.5000001490116208)
			r20 = (r31 * 0)
			r31 = (r20 * 0)
			r32 = (r20 * (-1))
			r33 = (r20 * 0)
			r20 = (r32 * r26)
			r26 = (r32 * r28)
			r28 = (r32 * r21)
			r32 = fma(r29, r17, r22)
			r22 = fma(r29, r15, r30)
			r30 = (r1 < 0.0010000000474974513)
			r21 = fma(r31, r13, r20)
			r13 = fma(r31, r27, r26)
			r27 = fma(r29, r24, r23)
			r29 = fma(r31, r16, r28)
			r31 = fma(r18, r19, r22)
			r22 = fma(r18, r14, r32)
			r32 = fma(r33, r17, r21)
			r21 = fma(r33, r24, r13)
			r24 = fma(r18, r12, r27)
			r18 = fma(r33, r15, r29)
			r15 = (r1 * (-0.73696553683865695))
			r1 = exp2(r15)
			r15 = fma(r1, (-2.5000001490116208), 2.5000001490116208)
			r1 = fma(r15, r14, r32)
			r32 = fma(r15, r12, r21)
			r21 = fma(r15, r19, r18)
			r15 = r21
			r21 = r1
			r1 = r32
			if r30 then
				r30 = (r19 * r19)
				r32 = fma(r14, r14, r30)
				r30 = fma(r12, r12, r32)
				r32 = rsq(r30)
				r30 = (r32 * r19)
				r19 = (r32 * r14)
				r14 = (r32 * r12)
				r12 = fma(r30, (-0.0010000000474974513), r31)
				r30 = fma(r19, (-0.0010000000474974513), r22)
				r19 = fma(r14, (-0.0010000000474974513), r24)
				r15 = r12
				r21 = r30
				r1 = r19
			end
			r19 = (0.0 - r15)
			r15 = (r31 + r19)
			r19 = (0.0 - r21)
			r21 = (r22 + r19)
			r19 = (0.0 - r1)
			r1 = (r24 + r19)
			r19 = (r15 * r4)
			r30 = (r15 * r6)
			r12 = fma(r21, r2, r19)
			r19 = (r15 * r9)
			r15 = fma(r21, r7, r30)
			r30 = fma(r1, r5, r12)
			r12 = fma(r21, r10, r19)
			r21 = fma(r1, r8, r15)
			r15 = (0.0 + r30)
			r30 = fma(r1, r11, r12)
			r1 = (0.0 + r21)
			r21 = (r15 * r15)
			r12 = (0.0 + r30)
			r30 = fma(r1, r1, r21)
			r21 = fma(r12, r12, r30)
			r30 = sqrt(r21)
			r21 = (r30 < 0.0010000000474974513)
			r30 = r15
			r15 = r1
			r1 = r12
			if r21 then
				r21 = (r31 * r6)
				r12 = (r31 * r9)
				r19 = (r31 * r4)
				r14 = fma(r22, r7, r21)
				r21 = fma(r22, r10, r12)
				r12 = fma(r22, r2, r19)
				r19 = fma(r24, r8, r14)
				r14 = fma(r24, r11, r21)
				r21 = fma(r24, r5, r12)
				r12 = (0.0 + r19)
				r19 = (0.0 + r14)
				r14 = (0.0 + r21)
				r30 = r14
				r15 = r12
				r1 = r19
			end
			r19 = (r30 * r30)
			r12 = (r3 >= 0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = fma(r15, r15, r19)
			r19 = (r3 >= 0.090000003576278687)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r3 + 0)
			r32 = fma(r1, r1, r12)
			r12 = fma(r14, (-1), 1)
			r18 = rsq(r32)
			r32 = fma(r14, (-1), 1)
			r33 = A.ScaleAttr[3]
			r29 = fma(r14, (-1), 1)
			r27 = (0.0 - r21)
			r13 = fma(r14, r27, r14)
			r14 = fma(r19, 1.777777336261908, 1)
			r27 = (r3 + (-0.090000003576278687))
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = A.ScaleAttr[2]
			r16 = fma(r19, 1.777777336261908, 1)
			r28 = fma(r19, 1.777777336261908, 1)
			r19 = fma(r14, r13, r12)
			r12 = (0.0 - r3)
			r14 = fma(r21, r12, r21)
			r12 = A.ScaleAttr[4]
			K[10] = (r18 * r15)
			r15 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			r21 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			r23 = fma(r16, r13, r32)
			K[16] = (r18 * r1)
			r1 = fma(r27, 0.098901135969559448, 1.1599999666213989)
			r27 = (0.0 - W[16][3])
			r16 = (K[10] * r27)
			r27 = fma(r28, r13, r29)
			r28 = fma(r15, r14, r19)
			K[19] = (r18 * r30)
			r30 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r15 = (0.0 - W[16][1])
			r29 = (K[16] * r15)
			r15 = fma(r21, r14, r23)
			r21 = (0.0 - W[16][2])
			r23 = (0.0 - r16)
			r16 = fma(K[16], r21, r23)
			r23 = fma(r1, r14, r27)
			r27 = fma(r3, 1.25, r28)
			r28 = (0.0 - W[16][2])
			r14 = (K[19] * r28)
			r28 = (0.0 - W[16][3])
			r1 = (0.0 - r29)
			r29 = fma(K[19], r28, r1)
			r1 = fma(r3, 1.25, r15)
			r15 = (r16 * r16)
			r28 = fma(r3, 1.25, r23)
			r3 = (r25 * r27)
			r25 = (0.0 - W[16][1])
			r27 = (0.0 - r14)
			r14 = fma(K[10], r25, r27)
			r27 = (r1 * r17)
			r1 = fma(r29, r29, r15)
			r15 = (r28 * r33)
			K[7] = (r3 * D[3][2])
			r3 = fma(r14, r14, r1)
			K[20] = (r27 * D[3][3])
			r27 = rsq(r3)
			r3 = fma(r31, r12, r30)
			r31 = A.EmtMat1Attr[4]
			K[9] = (r15 * D[3][4])
			r15 = fma(r22, r12, r18)
			r22 = A.EmtMat0Attr[4]
			r18 = A.EmtMat2Attr[4]
			r30 = (r3 * r9)
			r9 = (r3 * r6)
			r6 = (r3 * r4)
			K[8] = (r14 * r27)
			K[18] = (r16 * r27)
			K[21] = (r29 * r27)
			r29 = fma(r15, r10, r30)
			r30 = fma(r24, r12, r19)
			r12 = (K[10] * K[8])
			r24 = fma(r15, r2, r6)
			r6 = fma(r15, r7, r9)
			r9 = (K[16] * K[18])
			r15 = (0.0 - r12)
			K[17] = fma(K[16], K[21], r15)
			r15 = fma(r30, r5, r24)
			r24 = fma(r30, r8, r6)
			r6 = (0.0 - r9)
			K[11] = fma(K[19], K[8], r6)
			r6 = (K[19] * K[21])
			K[13] = (r15 + r22)
			r15 = fma(r30, r11, r29)
			K[14] = (r24 + r31)
			r31 = (0.0 - r6)
			K[15] = fma(K[10], K[18], r31)
			K[12] = (r15 + r18)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r8)
			r8 = (K[20] * r5)
			r5 = (K[19] * r8)
			r9 = (K[9] * r7)
			r7 = fma(K[18], r6, r5)
			r5 = (K[10] * r8)
			r10 = (K[16] * r8)
			r8 = fma(K[21], r6, r5)
			r5 = fma(K[17], r9, r7)
			r7 = fma(K[8], r6, r10)
			r10 = fma(K[11], r9, r8)
			r8 = (r5 + K[13])
			r5 = (r10 + K[14])
			r10 = fma(K[15], r9, r7)
			r9 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = (r10 + K[12])
			r10 = (r9 * W[0][1])
			r7 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r11 = (r9 * W[8][1])
			r12 = (0.0 + r5)
			r5 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r7)
			r7 = fma(r8, W[2][2], r6)
			r6 = (r9 * W[3][1])
			r13 = fma(r8, W[8][2], r11)
			r11 = fma(r12, W[0][3], r5)
			r5 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r7)
			r7 = fma(r8, W[3][2], r6)
			r6 = fma(r12, W[8][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r5 + W[1][4])
			r5 = (r10 + W[2][4])
			r10 = fma(r12, W[3][3], r7)
			r7 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r5 + 0.10000000149011612)
			r5 = (r10 + W[3][4])
			r10 = fma(r11, W[7][2], r7)
			r7 = fma(r11, W[6][2], r14)
			r14 = (r9 * W[11][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r7)
			r7 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[9][2], r11)
			r11 = fma(r5, W[7][4], r9)
			r9 = fma(r5, W[6][4], r10)
			r5 = (1.0 / r11)
			r11 = fma(r12, W[11][3], r7)
			r7 = fma(r12, W[9][3], r14)
			r14 = (r6 + W[8][4])
			r6 = (r11 + W[11][4])
			r11 = (r7 + W[9][4])
			r7 = (r9 * r5)
			r5 = (r7 * r6)
			r2 = r14
			r3 = r11
			r1 = r5
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

