-- oink.industries
-- lua source: lua/zarev/vp/za0242/ew0242_crunch__splash_bot_in.lua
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
			r2 = A.EmtMat0Attr[1]
			r3 = A.EmtMat0Attr[2]
			r4 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[1]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r3 * r3)
			r12 = (r2 * r2)
			r13 = (r4 * r4)
			r14 = fma(r6, r6, r11)
			r11 = fma(r5, r5, r12)
			r12 = fma(r7, r7, r13)
			r13 = fma(r9, r9, r14)
			r14 = fma(r8, r8, r11)
			r11 = sqrt(r13)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r16 = sqrt(r15)
			r17 = (r11 > 0.0)
			r11 = (r12 > 0.0)
			r12 = (r1 + D[2][4])
			r18 = (r16 > 0.0)
			r16 = r13
			if r17 then
				r19 = rsq(r13)
				r16 = r19
			end
			r19 = r16
			if r11 then
				r13 = rsq(r14)
				r14 = r13
			else
				r14 = 0
			end
			if r18 then
				r13 = rsq(r15)
				r15 = r13
			else
				r15 = 0
			end
			r13 = (r12 * (-0.73696553683865695))
			r20 = exp2(r13)
			r21 = fma((-1.9576153129068878), r20, 1.9576153129068878)
			r20 = (0.0 - r21)
			r21 = (r12 + r20)
			r20 = (r21 * 2.5000001490116208)
			r21 = (r20 * 2.0000001313746907e-05)
			r20 = (r21 * 0)
			r22 = (r21 * (-1))
			r23 = (r21 * 0)
			r21 = r13
			r13 = (r12 * (-0.73696553683865695))
			r12 = exp2(r13)
			r13 = fma(r12, (-2.5000001490116208), 2.5000001490116208)
			if r17 then
				r12 = (r16 * r6)
				r24 = r12
			else
				r24 = 0
			end
			r12 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = r24
			if r18 then
				r24 = (r15 * r7)
				r28 = r24
			else
				r28 = 0
			end
			r24 = r28
			if (not r17) then
				r27 = 0
			end
			if (not r18) then
				r24 = 0
			end
			if r11 then
				r28 = (r14 * r5)
				r29 = r28
			else
				r29 = 0
			end
			r28 = r29
			if (not r11) then
				r28 = 0
			end
			if r11 then
				r29 = (r14 * r2)
				r30 = r29
			else
				r30 = 0
			end
			r29 = (r22 * r27)
			r31 = (r22 * r24)
			r32 = r30
			if r17 then
				r30 = (r16 * r3)
				r33 = r30
			else
				r33 = 0
			end
			r30 = r33
			if r18 then
				r33 = (r15 * r4)
				r21 = r33
			end
			r33 = r21
			if (not r11) then
				r32 = 0
			end
			if (not r17) then
				r30 = 0
			end
			if (not r18) then
				r33 = 0
			end
			r21 = (r22 * r28)
			if r17 then
				r22 = (r16 * r9)
				r16 = r22
			else
				r16 = 0
			end
			r22 = r16
			if r18 then
				r16 = (r15 * r10)
				r19 = r16
			end
			r16 = r19
			if r11 then
				r19 = (r14 * r8)
				r14 = r19
			else
				r14 = 2.5000001490116208
			end
			r19 = fma(r20, r30, r29)
			r29 = fma(r20, r33, r31)
			r31 = fma(r20, r32, r21)
			r20 = r14
			if (not r11) then
				r20 = 0
			end
			if (not r17) then
				r22 = 0
			end
			if (not r18) then
				r16 = 0
			end
			r18 = (r1 * (-0.73696553683865695))
			r17 = exp2(r18)
			r18 = fma((-1.9576153129068878), r17, 1.9576153129068878)
			r17 = (0.0 - r18)
			r18 = (r1 + r17)
			r17 = (r18 * 2.5000001490116208)
			r18 = (r17 * 2.0000001313746907e-05)
			r17 = (r18 * 0)
			r11 = (r18 * (-1))
			r14 = (r18 * 0)
			r18 = (r11 * r27)
			r27 = (r11 * r28)
			r28 = (r11 * r24)
			r11 = fma(r23, r22, r19)
			r19 = fma(r23, r20, r31)
			r31 = (r1 < 0.0010000000474974513)
			r24 = fma(r17, r30, r18)
			r18 = fma(r23, r16, r29)
			r29 = fma(r17, r32, r27)
			r27 = fma(r17, r33, r28)
			r33 = fma(r13, r12, r19)
			r19 = fma(r13, r25, r11)
			r11 = fma(r14, r22, r24)
			r22 = fma(r13, r26, r18)
			r18 = fma(r14, r20, r29)
			r20 = fma(r14, r16, r27)
			r27 = (r1 * (-0.73696553683865695))
			r1 = exp2(r27)
			r27 = fma(r1, (-2.5000001490116208), 2.5000001490116208)
			r1 = fma(r27, r25, r11)
			r11 = fma(r27, r26, r20)
			r20 = fma(r27, r12, r18)
			r18 = r20
			r20 = r1
			r1 = r11
			if r31 then
				r31 = (r12 * r12)
				r11 = fma(r25, r25, r31)
				r31 = fma(r26, r26, r11)
				r11 = rsq(r31)
				r31 = (r11 * r12)
				r12 = (r11 * r25)
				r25 = (r11 * r26)
				r26 = fma(r31, (-0.0010000000474974513), r33)
				r31 = fma(r12, (-0.0010000000474974513), r19)
				r12 = fma(r25, (-0.0010000000474974513), r22)
				r18 = r26
				r20 = r31
				r1 = r12
			end
			r12 = (0.0 - r18)
			r18 = (r33 + r12)
			r12 = (0.0 - r20)
			r20 = (r19 + r12)
			r12 = (0.0 - r1)
			r1 = (r22 + r12)
			r12 = (r18 * r2)
			r31 = (r18 * r5)
			r26 = (r18 * r8)
			r18 = fma(r20, r3, r12)
			r12 = fma(r20, r6, r31)
			r31 = fma(r20, r9, r26)
			r26 = fma(r1, r4, r18)
			r18 = fma(r1, r7, r12)
			r12 = fma(r1, r10, r31)
			r31 = (0.0 + r26)
			r26 = (0.0 + r18)
			r18 = (0.0 + r12)
			r12 = (r31 * r31)
			r1 = fma(r26, r26, r12)
			r12 = fma(r18, r18, r1)
			r1 = sqrt(r12)
			r12 = (r1 < 0.0010000000474974513)
			r1 = r31
			r31 = r26
			r26 = r18
			if r12 then
				r12 = (r33 * r8)
				r18 = (r33 * r5)
				r20 = (r33 * r2)
				r25 = fma(r19, r9, r12)
				r12 = fma(r19, r6, r18)
				r18 = fma(r19, r3, r20)
				r20 = fma(r22, r10, r25)
				r25 = fma(r22, r7, r12)
				r12 = fma(r22, r4, r18)
				r18 = (0.0 + r20)
				r20 = (0.0 + r25)
				r25 = (0.0 + r12)
				r1 = r25
				r31 = r20
				r26 = r18
			end
			r18 = (r1 * r1)
			r20 = A.RandomAttr[1]
			r25 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r27 = fma(r31, r31, r18)
			r18 = A.ScaleAttr[4]
			r14 = fma(r26, r26, r27)
			r27 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r13 = (r11 * 1)
			r11 = rsq(r14)
			K[18] = (r11 * r31)
			K[16] = (r11 * r26)
			K[15] = (r11 * r1)
			r11 = mn(0.0, r20)
			r20 = fma(r33, r18, r27)
			r33 = (0.0 - W[16][3])
			r27 = (K[18] * r33)
			r33 = (0.0 - W[16][1])
			r1 = (K[16] * r33)
			r33 = (0.0 - W[16][2])
			r26 = (K[15] * r33)
			r33 = (r20 * r8)
			r8 = (r20 * r2)
			r2 = (0.0 - W[16][2])
			r31 = (0.0 - r27)
			r27 = fma(K[16], r2, r31)
			r2 = (r11 + (-0.0))
			r11 = clamp(r2, 0.0, 1.0)
			r2 = (r12 * 1)
			r12 = (0.0 - W[16][3])
			r31 = (0.0 - r1)
			r1 = fma(K[15], r12, r31)
			r12 = (0.0 - W[16][1])
			r31 = (0.0 - r26)
			r26 = fma(K[18], r12, r31)
			r31 = (r27 * r27)
			r12 = (r11 + r25)
			K[19] = (r2 * D[3][3])
			K[17] = (r13 * D[3][4])
			r13 = fma(r1, r1, r31)
			r31 = (r12 * 1)
			r12 = fma(r19, r18, r16)
			r19 = (r20 * r5)
			r20 = A.EmtMat1Attr[4]
			r5 = fma(r26, r26, r13)
			K[20] = (r31 * D[3][2])
			r31 = rsq(r5)
			r5 = fma(r22, r18, r29)
			r29 = fma(r12, r9, r33)
			r9 = fma(r12, r3, r8)
			r3 = fma(r12, r6, r19)
			r6 = A.EmtMat0Attr[4]
			r19 = fma(r5, r10, r29)
			r29 = A.EmtMat2Attr[4]
			K[9] = (r26 * r31)
			K[12] = (r27 * r31)
			K[11] = (r1 * r31)
			r31 = fma(r5, r7, r3)
			r7 = fma(r5, r4, r9)
			r9 = (K[18] * K[9])
			r5 = (K[16] * K[12])
			r4 = (0.0 - r9)
			K[10] = fma(K[16], K[11], r4)
			r4 = (K[15] * K[11])
			r9 = (0.0 - r5)
			K[21] = fma(K[15], K[9], r9)
			K[7] = (r7 + r6)
			r6 = (0.0 - r4)
			K[13] = fma(K[18], K[12], r6)
			K[14] = (r31 + r20)
			K[8] = (r19 + r29)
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r8)
			r8 = (K[17] * r7)
			r7 = (K[20] * r6)
			r6 = (K[15] * r5)
			r9 = (K[18] * r5)
			r10 = fma(K[12], r7, r6)
			r6 = fma(K[11], r7, r9)
			r9 = (K[16] * r5)
			r5 = fma(K[10], r8, r10)
			r10 = fma(K[21], r8, r6)
			r6 = fma(K[9], r7, r9)
			r7 = (r5 + K[7])
			r5 = (r10 + K[14])
			r10 = fma(K[13], r8, r6)
			r8 = (0.0 + r7)
			r7 = (0.0 + r5)
			r5 = (r10 + K[8])
			r10 = (r8 * W[11][1])
			r6 = (r8 * W[10][1])
			r9 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (0.0 + r5)
			r5 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[8][2], r11)
			r11 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[8][3], r9)
			r9 = (r11 + W[11][4])
			r11 = (r5 + W[10][4])
			r5 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r2 = r10
			r3 = r5
			r1 = r11
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

